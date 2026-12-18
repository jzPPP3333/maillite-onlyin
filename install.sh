#!/bin/sh
# MailLite OnlyIn (Pure Read-Only Inbox) one-line installer for macOS & Linux (amd64 / arm64)
# Verifies official SHA-256 checksums against SHA256SUMS.txt before installing.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/jzPPP3333/maillite-onlyin/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/jzPPP3333/maillite-onlyin/main/install.sh | sh -s -- --version v1.3.16 --dir ~/.local/bin

set -eu

REPO="${MAILLITE_ONLYIN_REPO:-jzPPP3333/maillite-onlyin}"
VERSION="${VERSION:-}"
INSTALL_DIR="${INSTALL_DIR:-}"
BIN_NAME="${BIN_NAME:-maillite-onlyin}"

usage() {
  cat <<'EOF'
MailLite OnlyIn Installer (Pure Read-Only Inbox · SHA-256 Verified)

Options:
  --version <vX.Y.Z>  Install a specific release tag (default: latest release)
  --dir <path>        Target directory (default: /usr/local/bin if writable, else ~/.local/bin)
  --bin-name <name>   Installed executable name (default: maillite-onlyin)
  -h, --help          Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --version|-v)
      [ $# -ge 2 ] || { echo "Error: --version requires a value (e.g. v1.3.16)" >&2; exit 1; }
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
    echo "  https://github.com/${REPO}/releases/latest" >&2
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
    fi
  fi
}
trap cleanup EXIT INT TERM

if [ -z "$VERSION" ]; then
  API_JSON="${TMP_DIR}/latest.json"
  echo "==> Resolving latest release of ${REPO}..."
  fetch_url "https://api.github.com/repos/${REPO}/releases/latest" "$API_JSON"
  VERSION="$(sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' "$API_JSON" | head -n 1)"
  if [ -z "$VERSION" ]; then
    echo "Error: failed to resolve latest release tag from GitHub API." >&2
    exit 1
  fi
fi

case "$VERSION" in
  v*) ;;
  *)  VERSION="v${VERSION}" ;;
esac

if ! printf '%s\n' "$VERSION" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$'; then
  echo "Error: invalid version tag '$VERSION'." >&2
  exit 1
fi

ARCHIVE_NAME="maillite-onlyin-${VERSION}-${OS}-${ARCH}.tar.gz"
INNER_BIN="maillite-onlyin-${OS}-${ARCH}"
BASE_DL="https://github.com/${REPO}/releases/download/${VERSION}"

ARCHIVE_PATH="${TMP_DIR}/${ARCHIVE_NAME}"
SUMS_PATH="${TMP_DIR}/SHA256SUMS.txt"

echo "==> Downloading ${ARCHIVE_NAME} & SHA256SUMS.txt ..."
fetch_url "${BASE_DL}/${ARCHIVE_NAME}" "$ARCHIVE_PATH"
fetch_url "${BASE_DL}/SHA256SUMS.txt" "$SUMS_PATH"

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

echo "==> Installed MailLite OnlyIn (${VERSION}) to ${DEST_BIN}"
echo "    Start server: ${BIN_NAME} serve --open"
