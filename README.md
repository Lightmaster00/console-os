# console-os

A [Bazzite](https://bazzite.gg) image for a living-room PC with AMD graphics. It starts
in Steam Gaming Mode and is built on top of `bazzite-deck:stable`.

## Updates

Every 6 hours, GitHub checks whether Bazzite has published a new stable image. The image is
rebuilt only then, or when this repository changes. A check that finds nothing new takes a
few seconds and publishes nothing, so the PC has nothing to download.

A rebuild also takes the latest stable Borne, but Borne updates itself on the PC anyway.

The PC downloads a new image in the background and uses it at the next restart. To get it
right away: `sudo bootc upgrade`, then restart.

To rebuild by hand: **Actions → Build container image → Run workflow**, with "Build even if
Bazzite has not changed" ticked.

GitHub pauses the 6-hour check after 60 days without activity in the repository: it emails
you, and **Actions → Build container image → Enable workflow** starts it again.

If something breaks, `sudo bootc rollback` and a restart bring back the previous version.

## What it adds

- **Switch Pro Controllers**: the Bluetooth adapter is named "Nintendo", a known
  workaround for random disconnections. When the link is lost all the same, the PC calls
  the controller back for about three minutes.
- **Wake from sleep**: the Bluetooth adapter and paired controllers may wake the PC.
  This depends on the adapter, and does not work when the PC is fully off.
- **Controllers turn off with the PC**: they are disconnected at shutdown.
- **Sound over HDMI**: a larger sound buffer (43 ms), against cuts in games and videos.
- **[Borne](https://github.com/Lightmaster00/borne)**, installed in the user's home at
  first login and added to Steam once a Steam account is signed in. It then updates
  itself. FUSE is included to play from the network.

## Install

Install Bazzite with Steam Gaming Mode, then:

```
sudo bootc switch ghcr.io/lightmaster00/console-os:latest
systemctl reboot
```

After pairing a new controller: `sudo systemctl restart console-controllers`

If you uninstall Borne, it stays uninstalled. To get it back, run
`/usr/share/console-os/Borne/install.sh`.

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
