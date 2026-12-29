#!/usr/bin/env bash
# Writes requirements.txt and requirements-build.txt again: every Python package at its version
# and checksums. Change the versions below, run this, run the tests, release.
# Needs podman (or set DOCKER=docker).
set -euo pipefail
cd "$(dirname "$0")/.."
out=$("${DOCKER:-podman}" run --rm -i --user 1000 -e HOME=/tmp docker.io/library/python:3.11-slim bash -s <<'IN'
set -euo pipefail
cd /tmp
python -m venv v
v/bin/pip install -q uv >&2
printf 'XenAPI==26.24.0\nanthropic==2.19.0\nsegno==1.6.6\ncryptography==51.0.1\n' >r.in
printf 'setuptools\nwheel\n' >b.in
v/bin/uv pip compile -q --universal --generate-hashes --python-version 3.11 --no-header r.in -o r.txt >&2
v/bin/uv pip compile -q --universal --generate-hashes --python-version 3.11 --no-header b.in -o b.txt >&2
echo ===R; cat r.txt; echo ===B; cat b.txt
IN
)
{
  echo "# Every package at its version and checksums, so setup.sh installs exactly these."
  echo "# Written by scripts/lock.sh."
  awk '/^===R/{f=1;next} /^===B/{f=0} f' <<<"$out"
} >requirements.txt
{
  echo "# What builds a package from source, installed first (also by scripts/lock.sh)."
  awk '/^===B/{f=1;next} f' <<<"$out"
} >requirements-build.txt
