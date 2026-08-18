#!/bin/bash
# Fase 02 — build environment untuk LineageOS 20.
set -e

sudo apt update
sudo apt install -y \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  git git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev \
  libelf-dev liblz4-tool libsdl1.2-dev libssl-dev libxml2 libxml2-utils \
  lzop pngcrush rsync schedtool squashfs-tools xsltproc zip zlib1g-dev \
  python3 python-is-python3 device-tree-compiler android-sdk-libsparse-utils

mkdir -p ~/bin
curl -s https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo

grep -q 'export PATH=~/bin' ~/.bashrc || {
  echo 'export PATH=~/bin:$PATH'            >> ~/.bashrc
  echo 'export USE_CCACHE=1'                >> ~/.bashrc
  echo 'export CCACHE_EXEC=/usr/bin/ccache' >> ~/.bashrc
  echo 'export CCACHE_DIR=~/.ccache'        >> ~/.bashrc
}

export PATH=~/bin:$PATH
ccache -M 100G
ccache -o compression=true
ccache -s

echo
echo "Selesai. Jalankan 'source ~/.bashrc' lalu tools/03-sync.sh"
