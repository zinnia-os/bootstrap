#!/bin/bash

set -e

JINX="$(realpath $1)"
BUILD_DIR="$(realpath $2)"
INITRAMFS_DIR="$BUILD_DIR/initramfs"
INITRAMFS_PATH="$(realpath $3)"
BASE_DIR="$(realpath "$(dirname "$0")/..")"

# Make sure the initramfs doesn't already exist.
rm -f $INITRAMFS_PATH
mkdir -p $INITRAMFS_DIR

# Install all the programs we want in the initrd to the directory.
cd $BUILD_DIR

# We want these packages in the initramfs.
PKGS=(
    zinnia
    mlibc
    bash
    coreutils
    zinnia-utils
)
$JINX install -f $INITRAMFS_DIR "${PKGS[@]}"

# `tar` operates on the CWD.
cd $INITRAMFS_DIR

# Init script.
rm -f init
install -m 755 "$BASE_DIR/extras/initramfs/init" init

# Create empty directories
mkdir -p dev sys realfs tmp root
[ -L lib ] || ln -sfn usr/lib lib
[ -L bin ] || ln -sfn usr/bin bin

FILES=(
    # Base directories
    init
    lib
    bin

    # Libraries
    usr/lib/ld.so
    usr/lib/libc.so*
    usr/lib/libpthread.so*
    usr/lib/libreadline.so*
    usr/lib/libtinfow.so*
    usr/lib/libintl.so*
    usr/lib/libiconv.so*

    # Shell
    usr/bin/bash
    usr/bin/sh

    # zinnia-utils
    usr/bin/mount
    usr/bin/umount
    usr/bin/insertmod
    usr/bin/kmsg

    # coreutils
    usr/bin/basename
    usr/bin/cat
    usr/bin/chmod
    usr/bin/cp
    usr/bin/echo
    usr/bin/env
    usr/bin/head
    usr/bin/ln
    usr/bin/ls
    usr/bin/mkdir
    usr/bin/mknod
    usr/bin/od
    usr/bin/rm
    usr/bin/sleep
    usr/bin/stat
)

# Kernel modules (optional because there may be none compiled).
shopt -s nullglob
FILES+=(usr/share/zinnia/modules/*)
shopt -u nullglob
echo "Installing:" ${FILES[@]}

tar --format=ustar --owner 0 --group 0 --no-recursion -cf $INITRAMFS_PATH \
    dev sys realfs tmp root usr usr/bin usr/lib usr/share usr/share/zinnia
tar --format=ustar --owner 0 --group 0 -rf $INITRAMFS_PATH "${FILES[@]}"
