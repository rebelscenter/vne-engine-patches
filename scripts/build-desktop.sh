#!/usr/bin/env bash
# Build the standalone engine only. No VNE helper, app, installer or signing material.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
case "${1:-}" in
  macos-arm64) os=darwin; arch=arm64; file=sing-box-darwin-arm64 ;;
  windows-x64) os=windows; arch=amd64; file=sing-box.exe ;;
  *) echo 'Usage: bash scripts/build-desktop.sh macos-arm64|windows-x64' >&2; exit 2 ;;
esac
export GOTOOLCHAIN="go$(cat "$ROOT/go.version")" GOWORK=off
bash "$ROOT/scripts/singbox-src.sh"
tag="$(cat "$ROOT/upstream.version")"
cd "$ROOT/out/sing-box"
CGO_ENABLED=0 GOOS="$os" GOARCH="$arch" go build -trimpath \
  -ldflags="-s -w -X github.com/sagernet/sing-box/constant.Version=${tag#v}" \
  -tags=with_gvisor,with_quic,with_wireguard,with_utls,with_clash_api -o "$ROOT/out/$file" ./cmd/sing-box
echo "Built $ROOT/out/$file"
