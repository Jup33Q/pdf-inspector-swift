#!/usr/bin/env bash
# Build the PdfInspectorFFI XCFramework + regenerate UniFFI Swift bindings.
#
# Slices:
#   ios       aarch64-apple-ios
#   ios-sim   aarch64-apple-ios-sim + x86_64-apple-ios (lipo'd; the x86_64
#             simulator target keeps the historical `x86_64-apple-ios` name)
#   macos     aarch64-apple-darwin
#
# Requires: full Xcode (iOS SDKs) — we set DEVELOPER_DIR ourselves because the
# system xcode-select may point at CommandLineTools — plus rustup targets
# (added below if missing) and `uniffi-bindgen` CLI matching the `uniffi`
# crate version in ffi-core/Cargo.toml (`cargo install uniffi --features cli`).
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
if [ ! -d "$DEVELOPER_DIR/Platforms/iPhoneOS.platform" ]; then
    echo "error: full Xcode with iOS platform not found at $DEVELOPER_DIR" >&2
    exit 1
fi

SWIFT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$SWIFT_DIR")"
BUILD_DIR="$SWIFT_DIR/build"
XCFRAMEWORK_OUT="$SWIFT_DIR/Frameworks/PdfInspectorFFI.xcframework"
BINDINGS_OUT="$BUILD_DIR/bindings"
HEADERS_DIR="$BUILD_DIR/headers"

cd "$ROOT"

for target in aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios aarch64-apple-darwin; do
    if ! rustup target list --installed | grep -qx "$target"; then
        rustup target add "$target"
    fi
done

echo "==> cargo build --release (4 targets)"
for target in aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios aarch64-apple-darwin; do
    cargo build --release -p ffi-core --target "$target"
done

rm -rf "$BUILD_DIR" "$XCFRAMEWORK_OUT"
mkdir -p "$BINDINGS_OUT" "$HEADERS_DIR" "$BUILD_DIR/ios-sim"

echo "==> lipo simulator slices"
lipo -create \
    "$ROOT/target/aarch64-apple-ios-sim/release/libffi_core.a" \
    "$ROOT/target/x86_64-apple-ios/release/libffi_core.a" \
    -output "$BUILD_DIR/ios-sim/libffi_core.a"

echo "==> uniffi-bindgen generate (Swift)"
# uniffi.toml (crate root of ffi-core) is auto-discovered from the library
# metadata: it renames the FFI module to PdfInspectorFFI.
uniffi-bindgen generate \
    --library "$ROOT/target/aarch64-apple-darwin/release/libffi_core.a" \
    --language swift \
    --out-dir "$BINDINGS_OUT"

# SwiftPM only auto-loads a modulemap named exactly `module.modulemap` from
# an XCFramework's Headers dir; rename UniFFI's `PdfInspectorFFI.modulemap`
# (the module name inside stays `PdfInspectorFFI`).
cp "$BINDINGS_OUT/PdfInspectorFFI.h" "$HEADERS_DIR/"
cp "$BINDINGS_OUT/PdfInspectorFFI.modulemap" "$HEADERS_DIR/module.modulemap"

echo "==> xcodebuild -create-xcframework"
xcodebuild -create-xcframework \
    -library "$ROOT/target/aarch64-apple-ios/release/libffi_core.a" -headers "$HEADERS_DIR" \
    -library "$BUILD_DIR/ios-sim/libffi_core.a" -headers "$HEADERS_DIR" \
    -library "$ROOT/target/aarch64-apple-darwin/release/libffi_core.a" -headers "$HEADERS_DIR" \
    -output "$XCFRAMEWORK_OUT"

echo "==> install generated Swift bindings"
cp "$BINDINGS_OUT/PdfInspectorSwift.swift" "$SWIFT_DIR/Sources/PdfInspectorSwift/"

echo "==> done: $XCFRAMEWORK_OUT"
ls -la "$XCFRAMEWORK_OUT"
