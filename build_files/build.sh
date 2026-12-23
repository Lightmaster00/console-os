#!/bin/bash

set -ouex pipefail

# Copy our own files over the base image
cp -avf "/ctx/system_files"/. /
chmod 0755 /usr/libexec/console-controllers /usr/libexec/console-borne /usr/libexec/console-sunshine /usr/libexec/console-resume

# A controller whose Bluetooth link is lost (not one turned off) is called back by the PC:
# a Switch Pro Controller stays on without coming back by itself. BlueZ does this for
# headsets only, so controllers and keyboards (HID, 00001124) are added to its list.
/ctx/bluetooth-policy.sh /etc/bluetooth/main.conf

# Borne needs fusermount3 to play games from the network
command -v fusermount3 || dnf5 install -y fuse3

# Borne: the latest stable release, checked against its published hash. It is copied to
# the user's home at first login, because it updates itself from there.
BORNE_URL="https://github.com/Lightmaster00/borne/releases/latest/download"
BORNE_TAR="Borne-linux-x86_64.tar.gz"
mkdir -p /tmp/borne /usr/share/console-os
curl -fsSL --retry 3 -o "/tmp/borne/${BORNE_TAR}" "${BORNE_URL}/${BORNE_TAR}"
curl -fsSL --retry 3 -o /tmp/borne/SHA256SUMS "${BORNE_URL}/SHA256SUMS"
(cd /tmp/borne && grep "  ${BORNE_TAR}\$" SHA256SUMS | sha256sum -c -)
tar xzf "/tmp/borne/${BORNE_TAR}" --no-same-owner -C /usr/share/console-os
test -x /usr/share/console-os/Borne/install.sh

# Sunshine (remote screen with Moonlight), the system package: unlike the Flatpak, it
# can capture Steam Gaming Mode, through KMS, which needs CAP_SYS_ADMIN
dnf5 -y copr enable lizardbyte/stable
dnf5 -y install Sunshine
dnf5 -y copr disable lizardbyte/stable
SUNSHINE_BIN="$(readlink -f /usr/bin/sunshine)"
setcap cap_sys_admin+p "${SUNSHINE_BIN}"
grep -q cap_sys_admin <<<"$(getcap "${SUNSHINE_BIN}")"
rpm -ql Sunshine | grep -E "systemd|udev|firewalld" || true
systemctl --global enable app-dev.lizardbyte.app.Sunshine.service
if command -v firewall-offline-cmd >/dev/null; then
    for port in 47984/tcp 47989/tcp 47990/tcp 48010/tcp 47998-48000/udp; do
        firewall-offline-cmd --add-port="${port}"
    done
fi

systemctl enable console-controllers.service
systemctl enable console-controllers-sleep.service
systemctl --global enable console-borne.service
