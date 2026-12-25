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
docker run -d --init --name "$name" -p 127.0.0.1::32168 -v "$name:/data" "$image" >/dev/null
address=$(docker port "$name" 32168/tcp | head -1)
for _ in $(seq 1 90); do
    [[ $(docker logs "$name" 2>&1) == *'Detector ready'* ]] && break
    [[ $(docker inspect -f '{{.State.Running}}' "$name") == true ]] || break
    sleep 1
done
answer=$(curl -sS -m 30 -F "image=@$picture" "http://$address/v1/vision/detection" || true)
if [[ $answer == *'"label":"person"'* ]]; then
    echo "OK $model $(grep -oE '"inferenceMs":[0-9]+' <<<"$answer")"
else
    echo "FAILED $model: $answer"
    docker logs --tail 20 "$name"
    exit 1
fi
