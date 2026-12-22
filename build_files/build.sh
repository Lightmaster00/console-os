#!/bin/bash

set -ouex pipefail

# Copy our own files over the base image
cp -avf "/ctx/system_files"/. /
chmod 0755 /usr/libexec/console-controllers /usr/libexec/console-borne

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

systemctl enable console-controllers.service
systemctl enable console-controllers-sleep.service
systemctl --global enable console-borne.service
