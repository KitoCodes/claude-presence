#!/bin/zsh
# Redraws every picture in docs/. Needs Apple's Command Line Tools.
set -euo pipefail
cd "${0:A:h}/.."
mkdir -p build docs
# Command Line Tools can ship an SDK newer than their own compiler, which then can't build.
sdks=(/Library/Developer/CommandLineTools/SDKs/MacOSX26*.sdk(Nn))
if (( $#sdks )); then export SDKROOT=$sdks[-1]; fi
swiftc -swift-version 6 -target "$(uname -m)-apple-macosx14.0" Tools/pictures.swift -o build/pictures
build/pictures docs
