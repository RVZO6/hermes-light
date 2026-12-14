#!/usr/bin/env bash
# Build Hermes Light (the remote-only desktop client) from an official
# hermes-agent checkout, ad-hoc sign it, and zip it.
#
# Usage: build-light.sh SOURCE_DIR VERSION OUT_DIR
#   SOURCE_DIR  hermes-agent checked out at tag vVERSION
#   VERSION     e.g. 1.0.4
#   OUT_DIR     receives HermesLight-VERSION-mac-arm64.zip and SHA256SUMS
#
# Needs the Node and pnpm versions pinned in SOURCE_DIR/pm/lock.json on PATH.
set -euo pipefail

source_dir=$(cd "$1" && pwd)
version=$2
mkdir -p "$3"
out_dir=$(cd "$3" && pwd)

[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad version: $version" >&2; exit 2; }

pinned() { node -p "require('$source_dir/pm/lock.json').packages.$1.version"; }
want_node=$(pinned node)
want_pnpm=$(pinned pnpm)
have_node=$(node -v | sed 's/^v//')
have_pnpm=$(pnpm -v)
[ "$have_pnpm" = "$want_pnpm" ] || { echo "pnpm $want_pnpm required, found $have_pnpm" >&2; exit 1; }
[ "${have_node%%.*}" = "${want_node%%.*}" ] || { echo "node $want_node required, found $have_node" >&2; exit 1; }

# Never use a local signing identity: CI has none, and local builds must match it.
export CSC_IDENTITY_AUTO_DISCOVERY=false
export HERMES_DESKTOP_VARIANT=light
export HERMES_PAYLOAD_VERSION=$version

cd "$source_dir"
pnpm install --frozen-lockfile
# The packager never downloads Electron itself ("lazy installs are disabled").
node scripts/build/electron-runtime.mjs --source "$source_dir"

cd apps/desktop
rm -rf release
pnpm run build
# --dir: a plain .app. The DMG target needs Hermes's private Python toolchain.
pnpm run builder --mac --dir --publish never "-c.extraMetadata.version=$version"

app="release/mac-arm64/Hermes Light.app"
[ -d "$app" ] || { echo "missing $app" >&2; exit 1; }
# Packaging edits the bundle after Electron's own signature; re-sign ad hoc so
# Apple Silicon will run it.
codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app"

zip="HermesLight-$version-mac-arm64.zip"
rm -f "$out_dir/$zip"
ditto -c -k --keepParent "$app" "$out_dir/$zip"
(cd "$out_dir" && shasum -a 256 "$zip" > SHA256SUMS && cat SHA256SUMS)
