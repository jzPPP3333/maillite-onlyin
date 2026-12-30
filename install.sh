#!/bin/sh
# MailLite OnlyIn (Pure Read-Only Inbox) transition & bridge installer for macOS & Linux (amd64 / arm64)
# Resolves the latest `onlyin-v*` release from jzPPP3333/MailLite (with automatic fallback to legacy jzPPP3333/maillite-onlyin releases)
# and verifies official SHA-256 checksums against SHA256SUMS.txt before installing.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/jzPPP3333/MailLite/main/install-onlyin.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/jzPPP3333/maillite-onlyin/main/install.sh | sh -s -- --version v1.3.19 --dir ~/.local/bin

set -eu

PRIMARY_REPO="${MAILLITE_REPO:-jzPPP3333/MailLite}"
LEGACY_REPO="${MAILLITE_ONLYIN_REPO:-jzPPP3333/maillite-onlyin}"
VERSION="${VERSION:-}"
INSTALL_DIR="${INSTALL_DIR:-}"
BIN_NAME="${BIN_NAME:-maillite-onlyin}"

usage() {
  cat <<'EOF'
MailLite OnlyIn Installer (Pure Read-Only Inbox · SHA-256 Verified)

Note: MailLite OnlyIn has merged back into jzPPP3333/MailLite under `onlyin-v*` release tags.

Options:
  --version <ver>     Install a specific release tag (default: latest onlyin-v* release)
  --dir <path>        Target directory (default: /usr/local/bin if writable, else ~/.local/bin)
  --bin-name <name>   Installed executable name (default: maillite-onlyin)
  -h, --help          Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --version|-v)
      [ $# -ge 2 ] || { echo "Error: --version requires a value (e.g. v1.3.19)" >&2; exit 1; }
      VERSION="$2"
      shift 2
      ;;
    --dir|-d)
      [ $# -ge 2 ] || { echo "Error: --dir requires a directory path" >&2; exit 1; }
      INSTALL_DIR="$2"
      shift 2
      ;;
    --bin-name)
      [ $# -ge 2 ] || { echo "Error: --bin-name requires a binary name" >&2; exit 1; }
      BIN_NAME="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument '$1' (use --help for usage)" >&2
      exit 1
      ;;
  esac
done

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: required command '$1' not found in PATH." >&2
    exit 1
  fi
}

fetch_url() {
  url="$1"
  out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 "$url" -o "$out"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url"
  else
    echo "Error: neither 'curl' nor 'wget' is available." >&2
    exit 1
  fi
}

try_fetch_url() {
  url="$1"
  out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 2 "$url" -o "$out" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url" 2>/dev/null
  else
    return 1
  fi
}

compute_sha256() {
  file="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$file" | awk '{print $NF}'
  else
    echo "Error: no SHA-256 tool found (need sha256sum, shasum, or openssl)." >&2
    exit 1
  fi
}

need_cmd uname
need_cmd tar
need_cmd awk
need_cmd mktemp

UNAME_S="$(uname -s)"
case "$UNAME_S" in
  Darwin) OS="darwin" ;;
  Linux)  OS="linux" ;;
  *)
    echo "Error: unsupported OS '$UNAME_S'. Please download Windows/other builds from:" >&2
    echo "  https://github.com/${PRIMARY_REPO}/releases" >&2
    exit 1
    ;;
esac

UNAME_M="$(uname -m)"
case "$UNAME_M" in
  x86_64|amd64)  ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *)
    echo "Error: unsupported CPU architecture '$UNAME_M' (supported: amd64, arm64)." >&2
    exit 1
    ;;
esac

TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t maillite-onlyin-install)"
cleanup() {
  if [ -n "${TMP_DIR:-}" ] && [ -d "$TMP_DIR" ]; then
    if [ "$OS" = "darwin" ] && [ -d "${HOME:-}/.Trash" ]; then
      mv "$TMP_DIR" "${HOME}/.Trash/maillite_onlyin_installer_tmp_$$_$(date +%s)" 2>/dev/null || true
    else
      rm -rf "$TMP_DIR" 2>/dev/null || true
    fi
  fi
}
trap cleanup EXIT INT TERM

extract_latest_onlyin_tag() {
  json_file="$1"
  awk '
    BEGIN { RS="\"tag_name\"[[:space:]]*:[[:space:]]*\"" }
    NR > 1 {
      tag = $0
      sub(/".*/, "", tag)
      chunk = $0
      sub(/\}[[:space:]]*,[[:space:]]*\{.*/, "", chunk)
      is_draft = (chunk ~ /"draft"[[:space:]]*:[[:space:]]*true/)
      is_pre = (chunk ~ /"prerelease"[[:space:]]*:[[:space:]]*true/)
      if (!is_draft && !is_pre && tag ~ /^onlyin-v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$/) {
        print tag
        exit
      }
    }
  ' "$json_file"
}

TARGET_REPO="$PRIMARY_REPO"
RELEASE_TAG=""
SEMVER=""

if [ -z "$VERSION" ]; then
  API_JSON="${TMP_DIR}/releases.json"
  echo "==> Resolving latest OnlyIn release (onlyin-v*) from ${PRIMARY_REPO}..."
  if try_fetch_url "https://api.github.com/repos/${PRIMARY_REPO}/releases?per_page=30" "$API_JSON"; then
    RELEASE_TAG="$(extract_latest_onlyin_tag "$API_JSON")"
  fi
  if [ -n "$RELEASE_TAG" ]; then
    TARGET_REPO="$PRIMARY_REPO"
    SEMVER="${RELEASE_TAG#onlyin-}"
  else
    LEGACY_JSON="${TMP_DIR}/legacy_latest.json"
    echo "==> No 'onlyin-v*' release in ${PRIMARY_REPO} yet; falling back to ${LEGACY_REPO}..."
    fetch_url "https://api.github.com/repos/${LEGACY_REPO}/releases/latest" "$LEGACY_JSON"
    SEMVER="$(sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' "$LEGACY_JSON" | head -n 1)"
    if [ -z "$SEMVER" ]; then
      echo "Error: failed to resolve latest release tag from GitHub API." >&2
      exit 1
    fi
    TARGET_REPO="$LEGACY_REPO"
    RELEASE_TAG="$SEMVER"
  fi
else
  case "$VERSION" in
    onlyin-v*)
      RELEASE_TAG="$VERSION"
      SEMVER="${VERSION#onlyin-}"
      TARGET_REPO="$PRIMARY_REPO"
      ;;
    onlyin-*)
      SEMVER="v${VERSION#onlyin-}"
      RELEASE_TAG="onlyin-${SEMVER}"
      TARGET_REPO="$PRIMARY_REPO"
      ;;
    v*)
      SEMVER="$VERSION"
      RELEASE_TAG="onlyin-${VERSION}"
      ;;
    *)
      SEMVER="v${VERSION}"
      RELEASE_TAG="onlyin-${SEMVER}"
      ;;
  esac
fi

if ! printf '%s\n' "$SEMVER" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$'; then
  echo "Error: invalid version tag '$VERSION'." >&2
  exit 1
fi

ARCHIVE_NAME="maillite-onlyin-${SEMVER}-${OS}-${ARCH}.tar.gz"
INNER_BIN="maillite-onlyin-${OS}-${ARCH}"
ARCHIVE_PATH="${TMP_DIR}/${ARCHIVE_NAME}"
SUMS_PATH="${TMP_DIR}/SHA256SUMS.txt"

BASE_DL="https://github.com/${TARGET_REPO}/releases/download/${RELEASE_TAG}"
if ! try_fetch_url "${BASE_DL}/SHA256SUMS.txt" "$SUMS_PATH"; then
  if [ "$TARGET_REPO" = "$PRIMARY_REPO" ]; then
    TARGET_REPO="$LEGACY_REPO"
    RELEASE_TAG="$SEMVER"
    BASE_DL="https://github.com/${TARGET_REPO}/releases/download/${RELEASE_TAG}"
    fetch_url "${BASE_DL}/SHA256SUMS.txt" "$SUMS_PATH"
  else
    echo "Error: failed to download SHA256SUMS.txt from ${BASE_DL}" >&2
    exit 1
  fi
fi

echo "==> Downloading ${ARCHIVE_NAME} from ${TARGET_REPO} (${RELEASE_TAG}) ..."
fetch_url "${BASE_DL}/${ARCHIVE_NAME}" "$ARCHIVE_PATH"

EXPECTED_SHA="$(awk -v target="$ARCHIVE_NAME" '$2 == target || $2 == "*"target {print $1; exit}' "$SUMS_PATH")"
if [ -z "$EXPECTED_SHA" ]; then
  echo "Error: checksum entry for ${ARCHIVE_NAME} not found in SHA256SUMS.txt." >&2
  exit 1
fi

ACTUAL_SHA="$(compute_sha256 "$ARCHIVE_PATH")"
if [ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]; then
  echo "Error: SHA-256 verification FAILED for ${ARCHIVE_NAME}!" >&2
  echo "  Expected: ${EXPECTED_SHA}" >&2
  echo "  Actual:   ${ACTUAL_SHA}" >&2
  exit 1
fi
echo "==> SHA-256 verified (${ACTUAL_SHA})"

tar -xzf "$ARCHIVE_PATH" -C "$TMP_DIR"
EXTRACTED_BIN="${TMP_DIR}/${INNER_BIN}"
if [ ! -f "$EXTRACTED_BIN" ]; then
  echo "Error: expected binary '${INNER_BIN}' not found inside archive." >&2
  exit 1
fi
chmod 0755 "$EXTRACTED_BIN"

if [ -z "$INSTALL_DIR" ]; then
  if [ -d "/usr/local/bin" ] && [ -w "/usr/local/bin" ]; then
    INSTALL_DIR="/usr/local/bin"
  else
    INSTALL_DIR="${HOME}/.local/bin"
  fi
fi
mkdir -p "$INSTALL_DIR"

DEST_BIN="${INSTALL_DIR}/${BIN_NAME}"
mv -f "$EXTRACTED_BIN" "$DEST_BIN"
if [ "$OS" = "darwin" ] && command -v xattr >/dev/null 2>&1; then
  xattr -cr "$DEST_BIN" 2>/dev/null || true
fi

echo "==> Installed MailLite OnlyIn (${SEMVER}) to ${DEST_BIN}"
echo "    Start server: ${BIN_NAME} serve --open"
