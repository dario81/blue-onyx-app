# Blue Onyx for Home Assistant

A Home Assistant app that runs [Blue Onyx](https://github.com/xnorpx/blue-onyx), a local object
detection service, on the processor. It pairs with
[Clip Detect](https://github.com/dario81/clip-detect), and works with any program that can send
pictures to a Blue Onyx or CodeProject.AI address.

[Leggi in italiano](README.it.md)

## Install

You need Home Assistant OS on a 64-bit Intel or AMD computer.

1. Open **Settings > Apps > App store**.
2. In the menu at the top right choose **Repositories** and add
   `https://github.com/dario81/blue-onyx-app`.
3. Install **Blue Onyx** and start it.

Home Assistant builds the app on your computer from the official Blue Onyx files, whose
integrity is checked. See the [documentation](blue_onyx/DOCS.md) for options and security.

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

[MIT](LICENSE)
