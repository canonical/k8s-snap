#!/bin/bash

# shellcheck disable=SC2034 # positional arg kept for build-component.sh interface.
VERSION="${2}"
INSTALL="${1}/bin"

mkdir -p "${INSTALL}"

export GOTOOLCHAIN=local
export CGO_ENABLED=1
# Only needed for Go < 1.27
if [[ "$(go env GOVERSION)" < "go1.27" ]]; then
	export GOEXPERIMENT=opensslcrypto
fi
export GOFLAGS="-tags=linux,cgo,ms_tls13kdf"

make build
cp bin/etcd "${INSTALL}/etcd"
