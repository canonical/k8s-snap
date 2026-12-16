#!/bin/bash

VERSION="0.16.0"
DIR=$(realpath "$(dirname "${0}")")

CHARTS_PATH="$DIR/../../k8s/manifests/charts"

cd "$CHARTS_PATH" || exit

helm pull --repo https://openebs.github.io/rawfile-localpv rawfile-localpv --version $VERSION
