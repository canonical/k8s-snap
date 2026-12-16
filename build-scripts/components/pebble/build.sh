#!/bin/bash

# shellcheck disable=SC2034 # positional arg kept for build-component.sh interface.
VERSION="${2}"
INSTALL="${1}/bin"

mkdir -p "${INSTALL}"

go build -ldflags '-s -w' ./cmd/pebble
cp pebble "${INSTALL}/pebble"
