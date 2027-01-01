#!/usr/bin/env sh
# Makes python/requirements.txt and python/build.txt: every Python package of
# the image, with version and hashes. Run it after a change of
# python/requirements.in, or for newer packages. Needs uv.
#
# A release that is less than 7 days old is not taken: a stolen release is
# most often found in its first days.
set -eu
cd "$(dirname "$0")/../python"
BEFORE=$(date -u -d "7 days ago" +%Y-%m-%d)
for name in requirements build; do
  uv pip compile "$name.in" --python-version 3.11 --python-platform x86_64-manylinux_2_28 \
    --generate-hashes --exclude-newer "$BEFORE" --no-header --upgrade -q -o "$name.txt"
done
