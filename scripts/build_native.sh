#!/usr/bin/env bash
#
# Build the uplink-c native library for the current platform.
# Requires: Go 1.18+, make, git
#
# Usage:
#   ./scripts/build_native.sh           # build and install into the SDK
#   ./scripts/build_native.sh --clean   # remove cached build and rebuild

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SDK_DIR="$REPO_ROOT/storj_uplink"
BUILD_DIR="$REPO_ROOT/.uplink-c-build"

# Check prerequisites
for cmd in go make git; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: '$cmd' is required but not found in PATH." >&2
    exit 1
  fi
done

GO_VERSION=$(go version | grep -oP 'go1\.(\d+)' | grep -oP '\d+')
if [ "$GO_VERSION" -lt 18 ]; then
  echo "Error: Go 1.18+ required, found $(go version)" >&2
  exit 1
fi

# Clean if requested
if [ "${1:-}" = "--clean" ]; then
  echo "Cleaning previous build..."
  rm -rf "$BUILD_DIR"
fi

# Clone or update uplink-c
if [ ! -d "$BUILD_DIR" ]; then
  echo "Cloning uplink-c..."
  git clone --depth 1 https://github.com/storj/uplink-c.git "$BUILD_DIR"
else
  echo "Updating uplink-c..."
  cd "$BUILD_DIR" && git pull --depth 1 origin main
fi

# Build
echo "Building uplink-c..."
cd "$BUILD_DIR"
make build

# Detect platform and install
OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux)
    LIB_NAME="libuplink.so"
    DEST_DIR="$SDK_DIR/linux/lib"
    EXAMPLE_DEST="$SDK_DIR/example/linux/lib"
    ;;
  Darwin)
    LIB_NAME="libuplink.dylib"
    DEST_DIR="$SDK_DIR/macos/lib"
    EXAMPLE_DEST="$SDK_DIR/example/macos/lib"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    LIB_NAME="uplink.dll"
    DEST_DIR="$SDK_DIR/windows/lib"
    EXAMPLE_DEST="$SDK_DIR/example/windows/lib"
    ;;
  *)
    echo "Error: Unsupported OS '$OS'" >&2
    exit 1
    ;;
esac

SRC="$BUILD_DIR/.build/uplink/$LIB_NAME"

if [ ! -f "$SRC" ]; then
  echo "Error: Build output not found at $SRC" >&2
  exit 1
fi

mkdir -p "$DEST_DIR" "$EXAMPLE_DEST"
cp "$SRC" "$DEST_DIR/$LIB_NAME"
cp "$SRC" "$EXAMPLE_DEST/$LIB_NAME"

echo ""
echo "Native library built and installed:"
echo "  $DEST_DIR/$LIB_NAME"
echo "  $EXAMPLE_DEST/$LIB_NAME"
echo ""
echo "To run the example app:"
echo "  cd $SDK_DIR/example"
echo "  export LD_LIBRARY_PATH=$DEST_DIR:\$LD_LIBRARY_PATH"
echo "  flutter run -d linux"
