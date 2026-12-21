# console-os

A [Bazzite](https://bazzite.gg) image for a living-room PC with AMD graphics. It starts
in Steam Gaming Mode and is rebuilt every day on top of `bazzite-deck:stable`.

## What it adds

- **Switch Pro Controllers**: the Bluetooth adapter is named "Nintendo", a known
  workaround for random disconnections.
- **Wake from sleep**: the Bluetooth adapter and paired controllers may wake the PC.
  This depends on the adapter, and does not work when the PC is fully off.
- **Controllers turn off with the PC**: they are disconnected at shutdown.
- **FUSE**, needed by [Borne](https://github.com/Lightmaster00/borne) to play from the
  network. Borne itself is installed separately and updates itself.

## Install

Install Bazzite with Steam Gaming Mode, then:

```
sudo bootc switch ghcr.io/lightmaster00/console-os:latest
systemctl reboot
```

After pairing a new controller: `sudo systemctl restart console-controllers`

Go back to the previous version: `sudo bootc rollback`, then reboot.

Go back to plain Bazzite: `sudo bootc switch ghcr.io/ublue-os/bazzite-deck:stable`

## Change the image

- `build_files/build.sh`: packages and services
- `system_files/`: files copied as they are into the system

Never commit passwords, BIOS files, keys or `cosign.key`: the image is public.

## Signing (optional)

Create a key with `COSIGN_PASSWORD="" cosign generate-key-pair`, save the content of
`cosign.key` as the `SIGNING_SECRET` repository secret, and commit `cosign.pub`.

Based on [ublue-os/image-template](https://github.com/ublue-os/image-template).
