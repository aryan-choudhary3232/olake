#!/usr/bin/env bash
# Stops the clock first, then tests the image. One RESULT line per job, in milliseconds and bytes.
set -euo pipefail
end=$(date +%s%3N)
version=$(docker run --rm demo:test version)
[[ "$version" == *"go1.26.11 linux/$3" ]] || { echo "::error::unexpected image: $version"; exit 1; }
want=seed; [[ "$1" == warm ]] && want=changed
[[ "$version" == "demo $want "* ]] || { echo "::error::stale binary: $version"; exit 1; }
c=$(docker create demo:test); docker cp -q "$c:/app" /tmp/app; docker rm "$c" > /dev/null
bin_bytes=$(stat -c %s /tmp/app); sha=$(sha256sum /tmp/app | cut -c1-16)
img_bytes=$(docker image inspect demo:test --format '{{.Size}}')
gz_bytes=$(docker save demo:test | gzip -c | wc -c)
compile=$(( ${T2:-0} - ${T1:-0} ))
echo "RESULT|$1|$2|$3|$4|total_ms=$((end - T0))|host_compile_ms=$compile|bin=$bin_bytes|image=$img_bytes|gzip=$gz_bytes|sha=$sha|cpus=$(nproc)|$version" | tee -a "$GITHUB_STEP_SUMMARY"
