#!/bin/bash
# Usage: bluetooth-policy.sh <main.conf>: reconnection after a lost link, for controllers too.
set -euo pipefail
conf="$1"
base="0000-1000-8000-00805f9b34fb"
uuids="00001112-${base},0000111f-${base},0000110a-${base},0000110b-${base},00001124-${base}"

mkdir -p "$(dirname "${conf}")"
touch "${conf}"
# Our values only, once, at the head of [Policy]
sed -i -E '/^(ReconnectUUIDs|ReconnectAttempts|ReconnectIntervals)[[:space:]]*=/d' "${conf}"
grep -q '^\[Policy\]' "${conf}" || printf '\n[Policy]\n' >>"${conf}"
sed -i "/^\[Policy\]/a ReconnectUUIDs=${uuids}\nReconnectAttempts=10\nReconnectIntervals=1,2,4,8,16,30" "${conf}"
grep -q "^ReconnectUUIDs=${uuids}\$" "${conf}"
