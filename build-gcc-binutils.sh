#!/bin/bash
# Build arm-none-eabi Binutils + GCC for Linux and/or Windows hosts.
# Thin wrapper around ./build.sh --gcc-binutils (skips GDB, QEMU, newlib-nano;
# Newlib is still built — required for a usable gcc2 / libgcc / libstdc++).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_SH="$ROOT/build.sh"

usage() {
	cat <<EOF
Usage: $(basename "$0") [OPTIONS] [STAGE]

Build $TARGET Binutils and GCC (plus Newlib) via ./build.sh --gcc-binutils.
GDB, QEMU and newlib-nano are disabled. Default: Linux and Windows hosts.

Options (forwarded to build.sh):
  --linux-only       Linux-hosted toolchain only
  --windows-only     Windows/MinGW only (needs a completed Linux build)
  --hosts LIST       Comma-separated: linux-x64, windows-x64, linux-arm64,
                     windows-arm64
  --quick            Single-multilib smoke build under quick-<arch>/
  --debug            Debug host/target options (implies --no-strip)
  --no-strip         Keep symbols in host executables
  --no-package       Do not create bin-tar/*.tar.xz
  --tag NAME         Version label for --version strings
  --ld-warnings      Keep stock GNU ld execstack / RWX warnings
  --no-log           Console only (no build.log)
  -h, --help         Show this help

STAGE defaults to "start" (same as build.sh).

Examples:
  ./build-gcc-binutils.sh
  ./build-gcc-binutils.sh --linux-only
  ./build-gcc-binutils.sh --windows-only
  ./build-gcc-binutils.sh --quick --linux-only
  ./build-gcc-binutils.sh --hosts linux-x64,linux-arm64
  ./build-gcc-binutils.sh --no-package
EOF
}

if [[ ! -f $BUILD_SH ]]; then
	echo "error: missing $BUILD_SH" >&2
	exit 1
fi

# TARGET is only needed for the help text; build.sh owns the real value.
TARGET="arm-none-eabi"

forward=()
while [[ $# -gt 0 ]]; do
	case "$1" in
		-h|--help)
			usage
			exit 0
			;;
		--linux-only|--windows-only|--quick|--debug|--no-strip|--no-package|--ld-warnings|--no-log)
			forward+=("$1")
			;;
		--tag)
			if [[ $# -lt 2 ]]; then
				echo "error: --tag needs a value" >&2
				exit 1
			fi
			forward+=(--tag "$2")
			shift
			;;
		--hosts)
			if [[ $# -lt 2 ]]; then
				echo "error: --hosts needs a value" >&2
				exit 1
			fi
			forward+=(--hosts "$2")
			shift
			;;
		--tag=*|--hosts=*)
			forward+=("$1")
			;;
		--)
			shift
			forward+=(-- "$@")
			break
			;;
		-*)
			echo "error: unknown option: $1" >&2
			usage >&2
			exit 1
			;;
		*)
			forward+=("$1")
			shift
			break
			;;
	esac
	shift
done

if [[ $# -gt 0 ]]; then
	forward+=("$@")
fi

echo "=== build-gcc-binutils.sh → build.sh --gcc-binutils ${forward[*]:-} ==="
exec bash "$BUILD_SH" --gcc-binutils "${forward[@]}"
