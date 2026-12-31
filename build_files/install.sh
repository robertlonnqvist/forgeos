#!/bin/sh

set -eu

# Refresh the package metadata and apply updates newer than the base image.
dnf5 --refresh -y upgrade

# Remove stuff we dont need
dnf5 -y remove \
  firefox \
  firefox-langpacks \
  gnome-software \
  fedora-third-party

# Install the things we need
dnf5 -y install \
  zsh \
  gcc \
  gcc-c++ \
  glibc-devel \
  libxcrypt-compat \
  binutils \
  make \
  pkg-config \
  openssl-devel \
  openssl3-libs

dnf5 clean all
rm -rf \
  /run/dnf \
  /var/cache/* \
  /var/lib/dnf \
  /var/lib/dnf5 \
  /var/log/* \
  /var/tmp/* \
  /tmp/*
