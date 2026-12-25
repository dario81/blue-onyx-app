# Blue Onyx for Home Assistant

A Home Assistant app that runs [Blue Onyx](https://github.com/xnorpx/blue-onyx), a local object
detection service, on the processor. It pairs with
[Clip Detect](https://github.com/dario81/clip-detect), and works with any program that can send
pictures to a Blue Onyx or CodeProject.AI address.

[Leggi in italiano](README.it.md)

<img src="docs/images/result.jpg" width="700" alt="A person found in a garden, framed by Clip Detect">

**Contents:** [Install](#install) · [Options](#options) · [Models](#models) · [Examples](#examples) · [Web page and security](#web-page-and-security) · [Problems](#problems) · [Limits](#limits)

## Two projects that work together

| Project | What it is | What it does |
|---|---|---|
| [Clip Detect](https://github.com/dario81/clip-detect) | Integration | Gets pictures and recordings from the cameras, sends the frames to be analyzed, and gives your automations the result, the picture with the box and the clip. |
| [Blue Onyx for Home Assistant](https://github.com/dario81/blue-onyx-app) | App | Receives each frame and answers with the objects it finds and where they are. |

`camera → Clip Detect → Blue Onyx → Clip Detect → your automation`

To use them together, all inside Home Assistant:

1. Install and start the [Blue Onyx app](https://github.com/dario81/blue-onyx-app#install), then copy the address shown in its log.
2. Install [Clip Detect](https://github.com/dario81/clip-detect#installation) and enter that address.
3. Add your cameras in Clip Detect and create an automation from one of its blueprints.

Each one also works alone: Clip Detect accepts a Blue Onyx server on another computer, and the
app accepts pictures from other programs.

## Install

You need Home Assistant OS on a 64-bit Intel or AMD computer, with about 400 MB of free memory
and 400 MB of disk space.

1. Open **Settings → Apps → App store**. In the menu at the top right choose **Repositories**.

   <img src="docs/images/en/store.png" width="700" alt="The menu of the app store">

2. Press **Add** and enter `https://github.com/dario81/blue-onyx-app`.

   <img src="docs/images/en/repository.png" width="430" alt="Window for the address of the repository">

3. Go back to the store, open **Blue Onyx** and install it. Home Assistant builds the app on your
   computer from the official Blue Onyx files, whose integrity is checked: it can take a few minutes.
4. Press **Start**, and turn on **Start on boot** and **Watchdog**.

   <img src="docs/images/en/info.png" width="700" alt="The page of the app">

5. Open **Log**. The first start downloads the model (80 to 140 MB). When you read
   `Detector ready`, the app is working. A line near the top shows its **address**:

   <img src="docs/images/en/log.png" width="700" alt="The log with the address of the app">

6. Enter that address in [Clip Detect](https://github.com/dario81/clip-detect#installation):

   <img src="docs/images/en/clip-detect.png" width="430" alt="The address of the app in Clip Detect">

The address in the pictures is only an example: use the one in your log.

## Options

| Option | Default | Meaning |
|---|---|---|
| Model | `rf-detr-n` | See [Models](#models). A new model is downloaded at the next start, and the old one is deleted |
| Minimum confidence | 50 | Used when a program does not send its own value. Clip Detect sends its own |
| Objects | empty | Report only these, for **every** program that uses the app. Empty means all |
| Processor threads | 2 | Threads used for one picture |
| Log level | `info` | Detail in the log |

<details><summary>Show the page</summary>

<img src="docs/images/en/options.png" width="600" alt="The options of the app">

</details>

With Clip Detect it is better to leave **Objects** empty and choose them there, camera by camera.

## Models

The first model is right for most homes. These values were measured on an AMD Ryzen 7 5825U with 2
threads and three pictures: use them to compare the models, not to know the time on your computer.

| Model | Time for one picture | Compared with `rf-detr-n` | Memory |
|---|---|---|---|
| `rf-detr-n` | 0.2 s | 1× | 270 MB |
| `rt-detrv2-s` | 0.4 s | 2× | 310 MB |
| `rf-detr-s` | 0.5 s | 2.3× | 490 MB |
| `rt-detrv2-ms` | 0.6 s | 3× | 400 MB |
| `rf-detr-m` | 0.7 s | 3.5× | 570 MB |
| `rt-detrv2-m` | 0.8 s | 4× | 570 MB |

On an Intel N100, `rf-detr-n` takes about 0.5 seconds. All six models found the person in all three
pictures. With `rf-detr-n`, going from 1 to 2 threads cut the time from 0.36 to 0.2 seconds, while
4 threads gained little more (0.17).

The `rt-detrv2` models use some different names, such as `motorbike` instead of `motorcycle`.

## Examples

### With Clip Detect

This is the simplest way: Clip Detect takes the pictures from the cameras, asks this app what is in
them and gives the answer to your automations. See its
[examples](https://github.com/dario81/clip-detect/blob/main/docs/examples.md): alerts with the
picture, a dashboard, counting cars and more.

### Follow the app with sensors

These sensors work with the port closed. Replace the address with the one in your log, add the text
to `configuration.yaml` and restart Home Assistant:

```yaml
rest:
  - resource: http://local-blue-onyx:32168/prometheus
    scan_interval: 300
    sensor:
      - name: Blue Onyx analysis time
        unit_of_measurement: ms
        state_class: measurement
        value_template: "{{ value | regex_findall('blueonyx_inference_ms_avg ([0-9]+)') | first | default(0) }}"
      - name: Blue Onyx requests
        state_class: total_increasing
        value_template: "{{ value | regex_findall('blueonyx_requests_total ([0-9]+)') | first | default(0) }}"
```

A rising analysis time means that the processor is busy.

### From another program

Any program that supports CodeProject.AI or DeepStack can use the address of the app. If it runs on
another computer, [open the port](#web-page-and-security) first. To try it from a terminal:

```sh
curl -F "image=@picture.jpg" -F "min_confidence=0.6" \
  http://YOUR-HOME-ASSISTANT:32168/v1/vision/detection
```

The answer (shortened) lists every object with its position in pixels:

```json
{
  "success": true,
  "predictions": [
    {
      "label": "person",
      "confidence": 0.88385147,
      "x_min": 451, "y_min": 265, "x_max": 522, "y_max": 490
    }
  ],
  "count": 1,
  "inferenceMs": 283
}
```

## Web page and security

Blue Onyx has a web page for tests and statistics. **It has no password**, and anyone who reaches it
can change its settings. For this reason the port is closed. **Clip Detect does not need it.**

To open it on a network you trust:

1. In **Configuration**, section **Network**, turn on **Show disabled ports**.
2. Write `32168`, save and restart the app.
3. Go to `http://YOUR-HOME-ASSISTANT:32168`.

<img src="docs/images/en/network.png" width="600" alt="The network section with the closed port">

In **Image Test** choose a JPEG picture and press **Single Detection**:

<img src="docs/images/test-page.png" width="600" alt="The test page with a person found">

When you have finished, empty the field and restart the app to close the port. Never make it
reachable from the internet. Changes made in the web page are lost at the next restart: use the
options of the app.

## Problems

| Problem | What to do |
|---|---|
| The app stops at the first start | The model was not downloaded. Check the internet connection and start it again |
| `does not know the object "..."` | An object in the options has the wrong name. The log lists the valid ones, in English: `person`, not `persona` |
| Clip Detect cannot reach the server | Copy the address from the log, with `http://` and `:32168`, and check that the app is running |
| It is slow | Use `rf-detr-n`, and try 3 or 4 threads if the processor has at least 4 cores |
| Something is not found | Try a larger model, or lower the minimum confidence in the program that sends the pictures |

## Limits

- Processor only: graphics cards are not used.
- `amd64` only.
- Blue Onyx itself is in maintenance mode: its author fixes problems but adds no new features.

## Development

```sh
docker build -t blue-onyx-app:test blue_onyx
tests/smoke.sh blue-onyx-app:test rf-detr-n picture-with-a-person.jpg
```

To move to a new Blue Onyx version, change the version and the checksum in
`blue_onyx/Dockerfile`, then raise `version` in `blue_onyx/config.yaml`.

## License

[MIT](LICENSE). The pictures in the examples are [CC0](docs/images/SOURCES.md).
