#!/usr/bin/env bash
# Prepares out/sing-box: the upstream SagerNet/sing-box tree at the tag pinned in
# upstream.version with every patches/*.patch applied. All engine
# builds start from this script. A patch that no longer applies, or
# whose digest drifted from patches/SHA256SUMS, fails the build out loud.
#
#   bash scripts/singbox-src.sh            # prepare the patched tree
#   VNE_SINGBOX_PATCHES=none bash ...      # pristine upstream (control builds only)
set -euo pipefail
# Patches apply in glob order; pin it so every host sorts the same way.
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="$(tr -d ' \t\r\n' < "$ROOT/upstream.version")"
SRC="$ROOT/out/sing-box"
PATCHES="$ROOT/patches"

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

GO_PIN="go$(cat "$ROOT/go.version")"
export GOTOOLCHAIN="$GO_PIN" GOWORK=off
mkdir -p "$ROOT/out"
if [ ! -d "$SRC/.git" ]; then
  # autocrlf=false: a patch made on macOS must apply byte-for-byte on Windows.
  git -c core.autocrlf=false clone --depth 1 --branch "$TAG" https://github.com/SagerNet/sing-box "$SRC"
fi
git -C "$SRC" config core.autocrlf false
git -C "$SRC" fetch --depth 1 origin "refs/tags/$TAG:refs/tags/$TAG"
[ "$(git -C "$SRC" rev-parse "$TAG^{commit}")" = "$(cat "$ROOT/upstream.commit")" ] || {
  echo "unexpected upstream commit for $TAG" >&2
  exit 1
}
# A previous run left the tree patched; start every build from the pristine tag.
git -C "$SRC" reset -q --hard "$TAG"
# A patch may add files; reset keeps untracked ones, so a second apply would fail.
git -C "$SRC" clean -fdq

if [ "${VNE_SINGBOX_PATCHES:-}" = "none" ]; then
  echo "singbox-src: $TAG without patches (VNE_SINGBOX_PATCHES=none)"
  exit 0
fi

(
  cd "$PATCHES"
  for file in *.patch; do printf '%s  %s\n' "$(sha256_of "$file")" "$file"; done
) | cmp - "$PATCHES/SHA256SUMS" || { echo 'patch list or checksum mismatch' >&2; exit 1; }

for patch in "$PATCHES"/*.patch; do
  [ -e "$patch" ] || { echo "singbox-src: no patches in $PATCHES" >&2; exit 1; }
  name="$(basename "$patch")"
  if ! git -C "$SRC" apply --check "$patch"; then
    echo "singbox-src: $name does not apply to $TAG; rebase the patch" >&2
    exit 1
  fi
  git -C "$SRC" apply "$patch"
  echo "singbox-src: applied $name"
done
(cd "$SRC" && go mod edit -toolchain="$GO_PIN" && test "$(go env GOVERSION)" = "$GO_PIN")
# Exercise the same packages as the builds that ship with VNE.
(cd "$SRC" && env -u GOOS -u GOARCH CGO_ENABLED=0 go test -count=1 ./transport/v2rayxhttp/)
(cd "$SRC" && env -u GOOS -u GOARCH CGO_ENABLED=0 go test -count=1 -tags with_utls -run '^TestUTLS' ./common/tls/)
(cd "$SRC" && env -u GOOS -u GOARCH CGO_ENABLED=0 go test -count=1 -tags with_clash_api,badlinkname,tfogo_checklinkname0 -ldflags=-checklinkname=0 -run '^TestVNEReport' ./experimental/libbox/ ./service/oomkiller/)
(cd "$SRC" && env -u GOOS -u GOARCH CGO_ENABLED=0 go test -count=1 -tags badlinkname,tfogo_checklinkname0 -ldflags=-checklinkname=0 ./experimental/libbox/internal/oomprofile/)
(cd "$SRC" && env -u GOOS -u GOARCH CGO_ENABLED=0 go test -count=1 -run '^TestVNEURLTest' ./protocol/group/ ./route/)
echo "singbox-src: $TAG + $(ls "$PATCHES"/*.patch | wc -l | tr -d ' ') patch(es) in $SRC"
