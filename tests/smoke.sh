#!/bin/bash
# Starts the built image as Home Assistant would and checks one model.
# Usage: tests/smoke.sh IMAGE MODEL PICTURE_WITH_A_PERSON
set -euo pipefail
export MSYS_NO_PATHCONV=1
image=$1 model=$2 picture=$3
name="blue-onyx-smoke-$model"
cleanup() { docker rm -f "$name" >/dev/null 2>&1 || true; docker volume rm "$name" >/dev/null 2>&1 || true; }
trap cleanup EXIT
cleanup
docker volume create "$name" >/dev/null
printf '{"model":"%s","confidence":50,"objects":["person"],"threads":2,"log_level":"info"}' "$model" \
    | docker run --rm -i -v "$name:/data" --entrypoint sh "$image" -c 'cat > /data/options.json'
# What a service taken over by someone could leave behind: links that lead the
# next start, which works as root, to write elsewhere.
docker run --rm -v "$name:/data" --entrypoint sh "$image" -c '
    mkdir -p /data/blue-onyx/folder && cd /data/blue-onyx && echo intact > /data/victim
    for file in blue_onyx blue_onyx_config.json "$1.onnx" "$1.yaml" "$1.onnx.part" folder/x; do ln -s /data/victim "$file"; done
    chown -hR blueonyx:blueonyx /data/blue-onyx' sh "$model"
docker run -d --init --name "$name" -e SUPERVISOR_TOKEN=secret -e HASSIO_TOKEN=secret -p 127.0.0.1::32168 -v "$name:/data" "$image" >/dev/null
address=$(docker port "$name" 32168/tcp | head -1)
for _ in $(seq 1 90); do
    [[ $(docker logs "$name" 2>&1) == *'Detector ready'* ]] && break
    [[ $(docker inspect -f '{{.State.Running}}' "$name") == true ]] || break
    sleep 1
done
inside() { docker exec "$name" sh -c "$1"; }
problem() { echo "FAILED $model: $1"; exit 1; }
[[ $(inside 'cat /data/victim; stat -c %U /data/victim') == $'intact\nroot' ]] || problem "a file outside the folder was changed"
[[ -z $(inside 'find /data/blue-onyx -type l') ]] || problem "links were left in the folder"
[[ $(inside 'find /data/blue-onyx -user blueonyx') == /data/blue-onyx/blue_onyx_config.json ]] || problem "the service can change its own program"
# Only the same user may read the environment of the service
# shellcheck disable=SC2016
environment=$(docker exec -u blueonyx "$name" bash -c 'for p in /proc/[0-9]*; do
    [[ $(readlink "$p/exe") == /data/blue-onyx/blue_onyx ]] && tr "\0" "\n" < "$p/environ"
done; true' 2>/dev/null)
[[ $environment == *ORT_DYLIB_PATH=* ]] || problem "the environment of the service cannot be read"
[[ $environment != *TOKEN* ]] || problem "the service can read the token of Home Assistant"
answer=$(curl -sS -m 30 -F "image=@$picture" "http://$address/v1/vision/detection" || true)
if [[ $answer == *'"label":"person"'* ]]; then
    echo "OK $model $(grep -oE '"inferenceMs":[0-9]+' <<<"$answer")"
else
    echo "FAILED $model: $answer"
    docker logs --tail 20 "$name"
    exit 1
fi
