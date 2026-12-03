#!/usr/bin/env bash
# Build a snapd snap from a canonical/snapd ref on top of the latest/edge snapd payload.
# Temporary: stacked pod profiles need canonical/snapd#17730 and #18101, which no release has yet.
#
# Inputs (env vars or flags): SNAPD_REF (default refs/pull/18101/head), OUT, SNAPD_REPO.

set -euo pipefail

SNAPD_REPO="${SNAPD_REPO:-https://github.com/canonical/snapd.git}"
SNAPD_REF="${SNAPD_REF:-refs/pull/18101/head}"
OUT="${OUT:-$PWD/snapd-patched-amd64.snap}"

usage() {
  cat <<'EOF'
Usage: [SNAPD_REF=...] [OUT=...] build-patched-snapd.sh [--ref REF] [--out PATH] [--repo URL]
EOF
}

die() {
  echo "ERROR: $*" >&2
  exit 1
}

log() {
  printf '[build-patched-snapd] %s\n' "$*" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ref)  [[ $# -ge 2 ]] || die "--ref requires a value"; SNAPD_REF="$2"; shift 2 ;;
    --out|-o) [[ $# -ge 2 ]] || die "$1 requires a value"; OUT="$2"; shift 2 ;;
    --repo) [[ $# -ge 2 ]] || die "--repo requires a value"; SNAPD_REPO="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1 (see --help)" ;;
  esac
done

[[ "$(uname -m)" == "x86_64" ]] || die "expected x86_64/amd64 host, got $(uname -m)"
command -v snap >/dev/null 2>&1 || die "snap command not found"
command -v sudo >/dev/null 2>&1 || die "sudo command not found"

# Ensure host build prerequisites are installed (no-op if already present).
missing_pkgs=()
command -v git       >/dev/null 2>&1 || missing_pkgs+=(git)
command -v unsquashfs >/dev/null 2>&1 || missing_pkgs+=(squashfs-tools)
(command -v readelf >/dev/null 2>&1 && command -v strings >/dev/null 2>&1) || missing_pkgs+=(binutils)
(command -v getcap  >/dev/null 2>&1 && command -v setcap  >/dev/null 2>&1) || missing_pkgs+=(libcap2-bin)
command -v gcc       >/dev/null 2>&1 || missing_pkgs+=(gcc)
[[ -f /usr/include/stdlib.h ]]       || missing_pkgs+=(libc6-dev)
if [[ ${#missing_pkgs[@]} -gt 0 ]]; then
  log "Installing missing packages: ${missing_pkgs[*]}"
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l \
    apt-get install -y -qq --no-install-recommends "${missing_pkgs[@]}"
fi

mkdir -p "$(dirname "$OUT")"
OUT="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"

WORKDIR="$(mktemp -d -t snapd-patch.XXXXXX)"
cleanup() {
  sudo rm -rf "$WORKDIR"
}
trap cleanup EXIT

EDGE_SNAP="$WORKDIR/snapd-edge.snap"
ROOTFS="$WORKDIR/rootfs"
SRCDIR="$WORKDIR/snapd-src"

log "Downloading snapd latest/edge (amd64)..."
UBUNTU_STORE_ARCH=amd64 snap download snapd \
  --channel=latest/edge \
  --basename=snapd-edge \
  --target-directory="$WORKDIR" >/dev/null
[[ -s "$EDGE_SNAP" ]] || die "failed to download snapd latest/edge"

log "Unsquashing snapd-edge.snap as root (preserving xattrs and modes)..."
sudo unsquashfs -q -no-progress -d "$ROOTFS" "$EDGE_SNAP"

ORIG_BIN="$ROOTFS/usr/lib/snapd/snapd"
[[ -f "$ORIG_BIN" ]] || die "missing usr/lib/snapd/snapd in edge snap"

# Derive Go toolchain series, ELF interpreter, cgo/PIE linkage, and build tags from edge snap.
GO_VER=""
if command -v go >/dev/null 2>&1; then
  GO_VER="$(sudo go version -m "$ORIG_BIN" 2>/dev/null | awk '$1 == "go" {print $2; exit}' || true)"
fi
if [[ -z "$GO_VER" ]]; then
  # snapd's minidebuginfo step strips .go.buildinfo section headers; read runtime.buildVersion from rodata.
  GO_VER="$(sudo strings "$ORIG_BIN" | grep -oE '^go[0-9]+\.[0-9]+(\.[0-9]+)?$' | head -n1 || true)"
fi
if [[ -z "$GO_VER" && -f "$ROOTFS/snap/snapcraft.yaml" ]]; then
  GO_VER="go$(sed -nE 's/.*go\/([0-9]+\.[0-9]+)\/.*/\1/p' "$ROOTFS/snap/snapcraft.yaml" | head -n1)"
fi
[[ "$GO_VER" =~ ^go([0-9]+\.[0-9]+) ]] || die "could not derive Go version from edge snap (got: '${GO_VER}')"
GO_SERIES="${BASH_REMATCH[1]}"
GO_CHANNEL="${GO_SERIES}/stable"

INTERP="$(sudo readelf -l "$ORIG_BIN" | sed -n 's/.*\[Requesting program interpreter: \(.*\)\]/\1/p' | head -n1)"
[[ -n "$INTERP" ]] || die "could not read PT_INTERP from $ORIG_BIN"

DYN_INFO="$(sudo readelf -d "$ORIG_BIN")"
CGO_VAL=0
grep -q 'Shared library: \[libc\.so\.6\]' <<<"$DYN_INFO" && CGO_VAL=1
BUILDMODE_ARGS=()
grep -q 'PIE' <<<"$DYN_INFO" && BUILDMODE_ARGS=(-buildmode=pie)

BUILD_TAGS=""
if [[ -f "$ROOTFS/snap/snapcraft.yaml" ]]; then
  BUILD_TAGS="$(sed -n 's/^[[:space:]]*TAGS=(\([^)]*\)).*/\1/p' "$ROOTFS/snap/snapcraft.yaml" | head -n1 || true)"
fi
BUILD_TAGS="${BUILD_TAGS:-snapdusergo osusergo}"

log "Derived from edge snapd: go=${GO_VER} (channel ${GO_CHANNEL}), cgo=${CGO_VAL}, pie=${BUILDMODE_ARGS[*]:-none}, tags='${BUILD_TAGS}', interp=${INTERP}"

# Ensure Go from snap matches the derived Go series.
export PATH="/snap/bin:$PATH"
CURRENT_GO="$(go version 2>/dev/null | awk '{print $3}' || true)"
if [[ ! "$CURRENT_GO" =~ ^go${GO_SERIES//./\.}(\.|$) ]]; then
  log "Installing Go toolchain snap (${GO_CHANNEL})..."
  sudo snap wait system seed.loaded >/dev/null 2>&1 || true
  if snap list go >/dev/null 2>&1; then
    sudo snap refresh go --classic --channel="$GO_CHANNEL"
  else
    sudo snap install go --classic --channel="$GO_CHANNEL"
  fi
  hash -r
fi
log "Using $(go version) ($(command -v go))"

log "Fetching ${SNAPD_REPO} @ ${SNAPD_REF}..."
git init -q "$SRCDIR"
git -C "$SRCDIR" remote add origin "$SNAPD_REPO"
if git -C "$SRCDIR" fetch -q --depth=1 origin "$SNAPD_REF" 2>/dev/null; then
  git -C "$SRCDIR" checkout -q --detach FETCH_HEAD
else
  git -C "$SRCDIR" fetch -q --filter=blob:none origin
  git -C "$SRCDIR" checkout -q --detach "$SNAPD_REF"
fi

COMMIT_SHA="$(git -C "$SRCDIR" rev-parse --short=7 HEAD)"
BASE_VER="$(head -n1 "$SRCDIR/packaging/ubuntu-16.04/changelog" | sed -E 's/^[^(]*\(([^)]+)\).*/\1/')"
[[ -n "$BASE_VER" ]] || die "failed to read base version from packaging/ubuntu-16.04/changelog"
NEW_VER="${BASE_VER}+git.${COMMIT_SHA}"

log "Generating version files (${NEW_VER}) and compiling cmd/snapd..."
(
  cd "$SRCDIR"
  unset CC CXX CGO_CFLAGS CGO_CXXFLAGS CGO_LDFLAGS
  ./mkversion.sh "$NEW_VER"
  CGO_ENABLED="$CGO_VAL" go build \
    -buildvcs=false \
    -tags "$BUILD_TAGS" \
    "${BUILDMODE_ARGS[@]}" \
    -ldflags "-s -w -I ${INTERP}" \
    -o "$WORKDIR/snapd.new" \
    github.com/snapcore/snapd/cmd/snapd
)

NEW_INTERP="$(readelf -l "$WORKDIR/snapd.new" | sed -n 's/.*\[Requesting program interpreter: \(.*\)\]/\1/p' | head -n1)"
[[ "$NEW_INTERP" == "$INTERP" ]] || die "PT_INTERP mismatch on built binary: got '$NEW_INTERP', expected '$INTERP'"

sudo install -o root -g root -m 0755 "$WORKDIR/snapd.new" "$ROOTFS/usr/lib/snapd/snapd"
sudo install -o root -g root -m 0644 "$SRCDIR/data/info" "$ROOTFS/usr/lib/snapd/info"
sudo sed -i "s/^version:[[:space:]].*/version: ${NEW_VER}/" "$ROOTFS/meta/snap.yaml"

# Verify built binary executes cleanly against the snap's bundled jammy glibc and dynamic linker.
BUNDLED_LD="$ROOTFS/${INTERP#/snap/snapd/current/}"
[[ -x "$BUNDLED_LD" ]] || die "bundled dynamic linker not found at $BUNDLED_LD"
SMOKE_VER="$(sudo "$BUNDLED_LD" \
  --library-path "$ROOTFS/lib:$ROOTFS/usr/lib:$ROOTFS/usr/lib/x86_64-linux-gnu" \
  --argv0 snap "$ROOTFS/usr/lib/snapd/snapd" --version)"
grep -qF "$NEW_VER" <<<"$SMOKE_VER" || die "smoke run did not report expected version ${NEW_VER}: ${SMOKE_VER}"

# Verify (and re-assert if needed) snap-confine file capabilities and void dir permissions.
EXPECTED_CAPS="$(sudo cat "$ROOTFS/usr/lib/snapd/snap-confine.caps")"
ACTUAL_CAPS="$(sudo getcap "$ROOTFS/usr/lib/snapd/snap-confine" | awk '{print $2}')"
if [[ "$ACTUAL_CAPS" != "$EXPECTED_CAPS" ]]; then
  sudo setcap -q - "$ROOTFS/usr/lib/snapd/snap-confine" < "$ROOTFS/usr/lib/snapd/snap-confine.caps"
  ACTUAL_CAPS="$(sudo getcap "$ROOTFS/usr/lib/snapd/snap-confine" | awk '{print $2}')"
fi
[[ "$ACTUAL_CAPS" == "$EXPECTED_CAPS" ]] || die "snap-confine caps mismatch: got '$ACTUAL_CAPS', expected '$EXPECTED_CAPS'"
[[ "$(sudo stat -c '%a' "$ROOTFS/var/lib/snapd/void")" == "111" ]] || sudo chmod 0111 "$ROOTFS/var/lib/snapd/void"

log "Packing patched snapd snap -> ${OUT}..."
sudo rm -f "$OUT"
sudo snap pack "$ROOTFS" --filename="$OUT" >/dev/null
sudo chown "$(id -u):$(id -g)" "$OUT"

# Post-pack verification of xattrs and permissions inside the final squashfs.
sudo unsquashfs -q -no-progress -d "$WORKDIR/verify" "$OUT" usr/lib/snapd/snap-confine var/lib/snapd/void
PACKED_CAPS="$(sudo getcap "$WORKDIR/verify/usr/lib/snapd/snap-confine" | awk '{print $2}')"
PACKED_VOID_MODE="$(sudo stat -c '%a' "$WORKDIR/verify/var/lib/snapd/void")"
[[ "$PACKED_CAPS" == "$EXPECTED_CAPS" ]] || die "packed snap-confine caps mismatch: '$PACKED_CAPS'"
[[ "$PACKED_VOID_MODE" == "111" ]] || die "packed var/lib/snapd/void mode mismatch: '$PACKED_VOID_MODE'"

log "Built and verified ${OUT} (version ${NEW_VER}, $(du -h "$OUT" | awk '{print $1}'))"
echo "$OUT"
