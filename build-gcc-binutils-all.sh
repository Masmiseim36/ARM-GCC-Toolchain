#!/bin/bash
# Build arm-none-eabi Binutils + GCC for all supported hosts:
# Linux x64, Windows x64, Linux ARM64 and Windows ARM64.
# Thin wrapper around ./build-gcc-binutils.sh with a fixed --hosts list.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_SH="$ROOT/build-gcc-binutils.sh"
HOSTS="linux-x64,windows-x64,linux-arm64,windows-arm64"

usage() {
	cat <<EOF
Usage: $(basename "$0") [OPTIONS] [STAGE]

Build arm-none-eabi Binutils and GCC (plus Newlib) for all supported hosts
via ./build-gcc-binutils.sh --hosts $HOSTS

Options:
  --llvm-mingw DIR   Unpacked llvm-mingw release (the directory containing bin/),
                     the compiler for windows-arm64. Not needed if its bin/ is
                     already in PATH
  -h, --help         Show this help

All other options are forwarded, e.g. --quick, --no-package, --no-strip,
--tag NAME. See ./build-gcc-binutils.sh --help.

Prerequisites: ./prepare.sh --linux-arm64, and llvm-mingw from
https://github.com/mstorsjo/llvm-mingw/releases

Examples:
  ./build-gcc-binutils-all.sh --llvm-mingw ~/llvm-mingw-20261215-ucrt-ubuntu-22.04-x86_64
  ./build-gcc-binutils-all.sh --quick
EOF
}

if [[ ! -f $BUILD_SH ]]; then
	echo "error: missing $BUILD_SH" >&2
	exit 1
fi

llvm_mingw=""
forward=()
while [[ $# -gt 0 ]]; do
	case "$1" in
		-h|--help)
			usage
			exit 0
			;;
		--llvm-mingw)
			if [[ $# -lt 2 ]]; then
				echo "error: --llvm-mingw needs a value" >&2
				exit 1
			fi
			llvm_mingw="$2"
			shift
			;;
		--llvm-mingw=*)
			llvm_mingw="${1#--llvm-mingw=}"
			# The shell does not expand "~" after "=".
			llvm_mingw="${llvm_mingw/#\~\//$HOME/}"
			;;
		--hosts|--hosts=*|--linux-only|--windows-only)
			echo "error: $1 is not available here, this script always builds all hosts." >&2
			echo "       Use ./build-gcc-binutils.sh to select hosts." >&2
			exit 1
			;;
		*)
			forward+=("$1")
			;;
	esac
	shift
done

if [[ -n $llvm_mingw ]]; then
	if [[ ! -x $llvm_mingw/bin/aarch64-w64-mingw32-gcc ]]; then
		echo "error: no bin/aarch64-w64-mingw32-gcc in $llvm_mingw" >&2
		exit 1
	fi
	# Append: llvm-mingw also contains x86_64-w64-mingw32-gcc, which must not hide
	# the regular MinGW compiler used for windows-x64.
	PATH="$PATH:$(cd "$llvm_mingw/bin" && pwd)"
	export PATH
fi

exec bash "$BUILD_SH" --hosts "$HOSTS" "${forward[@]}"
