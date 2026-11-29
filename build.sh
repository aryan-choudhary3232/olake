#!/bin/sh
# The one build command both modes use, so only the place it runs differs.
# -buildvcs=false: the runner has .git and the container does not, which would change the binary.
set -eu
CGO_ENABLED=0 go build -buildvcs=false -trimpath -ldflags="-s -w" -o "$1" .
