# Blue Onyx

[Blue Onyx](https://github.com/xnorpx/blue-onyx) finds people, animals, vehicles and other
objects in pictures. This app runs it on the processor of your Home Assistant computer.

The [full guide](https://github.com/dario81/blue-onyx-app#readme) has screenshots, a comparison of the
models and examples ([in italiano](https://github.com/dario81/blue-onyx-app/blob/main/README.it.md)).

## Requirements

- A 64-bit Intel or AMD computer (`amd64`). Raspberry Pi and other ARM computers are not supported.
- About 400 MB of free memory with the default model.
- About 400 MB of disk space.
- Internet at the first start, to download the model (80 to 140 MB). After that it works offline.

## Start

1. Install the app and start it.
2. Open the **Log** tab and wait for `Detector ready`.
3. The log also shows the address for other apps and integrations, such as
   `http://a1b2c3d4-blue-onyx:32168`.

## Use it with Clip Detect

[Clip Detect](https://github.com/dario81/clip-detect) is the companion integration. It gets pictures and recordings from your
cameras, has this app analyze them, and gives the result to your automations.

1. Install [Clip Detect](https://github.com/dario81/clip-detect#installation) and restart Home Assistant.
2. Add the integration and enter the address shown in the log of this app. The network port can
   stay closed.
3. Add your cameras and create an automation from one of the Clip Detect blueprints.

## Options

| Option | Default | Meaning |
|---|---|---|
| Model | `rf-detr-n` | Larger models can be more accurate but are slower. |
| Minimum confidence | 50 | Used when a program does not send its own value. |
| Objects | empty | Report only these, in English. Empty means all. |
| Processor threads | 2 | Threads used for one picture. |
| Log level | `info` | Detail in the log. |

The `rt-detrv2` models use some different names, such as `motorbike` instead of `motorcycle`.
If a name is wrong, the app stops and the log lists the valid ones.

## Web page and security

Blue Onyx has a web page for tests and statistics. **It has no password**, and anyone who
reaches it can change its settings. For this reason the port is closed by default.

To open the page, turn on **Show disabled ports** in the **Network** section of the app, write
`32168`, save, restart the app and go to
`http://YOUR-HOME-ASSISTANT:32168`. Do this only on a
network you trust, and never make the port reachable from the internet.

Changes made in the web page are lost when the app restarts: use the app options instead.

## Problems

- **The app stops at the first start:** the model could not be downloaded. Check the internet
  connection and start it again.
- **It is slow:** use `rf-detr-n`, and try 3 or 4 threads if the processor has at least 4 cores.

## Licenses

This app is released under the MIT license, like Blue Onyx. The models come from the
`xnorpx/rf-detr` and `xnorpx/rt-detr2-onnx` collections on Hugging Face, which state the
Apache 2.0 license. This project is not affiliated with the author of Blue Onyx.
