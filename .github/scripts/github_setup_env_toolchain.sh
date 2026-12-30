#!/bin/bash -eux

# Simple script for setting up all toolchain dependencies for building Helium on macOS

if [ "$(uname -m)" = x86_64 ]; then
  # Homebrew has no Intel bottles any more and would build coreutils, OpenSSL
  # and CMake from source in every job. Provide the few tools used here instead.
  _dir="$(cd "$(dirname "$0")" && pwd)"
  sudo mkdir -p /usr/local/bin
  # Not a symlink: this binary is also `stat` and goes by the name it is run as.
  printf '#!/bin/sh\nexec /usr/bin/readlink "$@"\n' | sudo tee /usr/local/bin/greadlink > /dev/null
  sudo chmod 755 /usr/local/bin/greadlink
  sudo install -m 755 "$_dir/timeout_shim.py" /usr/local/bin/timeout
  command -v zstd sha256sum md5sum sha1sum
  [ "$(greadlink -f /tmp)" = /private/tmp ]
  timeout -k 5 -s SIGTERM 5s true
else
  brew install coreutils zstd --overwrite
fi

# Install Python dependencies from PyPI
pip3 install requests pillow --break-system-packages
