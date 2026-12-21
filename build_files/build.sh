#!/bin/bash

set -ouex pipefail

# Copy our own files over the base image
cp -avf "/ctx/system_files"/. /
chmod 0755 /usr/libexec/console-controllers

# Borne needs fusermount3 to play games from the network
command -v fusermount3 || dnf5 install -y fuse3

systemctl enable console-controllers.service
