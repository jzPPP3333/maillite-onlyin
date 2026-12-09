#!/bin/sh
# Extract structured bilingual release notes for MailLite OnlyIn from CHANGELOG.md
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"
CHANGELOG="${ROOT_DIR}/CHANGELOG.md"
CLIFF_CONFIG="${ROOT_DIR}/cliff.toml"
REPO="${MAILLITE_ONLYIN_REPO:-jzPPP3333/maillite-onlyin}"

RAW_TAG="${1:-Unreleased}"
case "$RAW_TAG" in
  Unreleased|unreleased) TARGET="Unreleased" ;;
  v*) TARGET="$RAW_TAG" ;;
  *)  TARGET="v${RAW_TAG}" ;;
esac

extract_section() {
  sec="$1"
  awk -v target="$sec" '
    index($0, "## [" target "]") == 1 {
      rest = substr($0, length("## [" target "]") + 1)
      if (rest == "" || substr(rest, 1, 1) == " ") { found = 1; next }
    }
    found && /^## \[/ { exit }
    found { print }
  ' "$CHANGELOG" | sed '/^---[[:space:]]*$/d'
}

NOTES=""
if [ -f "$CHANGELOG" ]; then
  NOTES="$(extract_section "$TARGET")"
  if [ -z "$(printf '%s' "$NOTES" | tr -d '[:space:]')" ] && [ "$TARGET" != "Unreleased" ]; then
    NOTES="$(extract_section "Unreleased")"
  fi
fi

if [ -z "$(printf '%s' "$NOTES" | tr -d '[:space:]')" ] && command -v git-cliff >/dev/null 2>&1 && [ -f "$CLIFF_CONFIG" ]; then
  NOTES="$(git-cliff --repository "$ROOT_DIR" --config "$CLIFF_CONFIG" --latest --strip all 2>/dev/null || true)"
fi

NOTES="$(printf '%s\n' "$NOTES" | awk 'NF {p=1} p' | awk '{ lines[NR] = $0 } NF { last = NR } END { for (i = 1; i <= last; i++) print lines[i] }')"
if [ -n "$NOTES" ]; then
  printf '%s\n\n' "$NOTES"
fi

cat <<'EOF'
<details>
<summary><strong>安装包说明 / Package Guide (MailLite OnlyIn · Pure Read-Only Inbox)</strong></summary>

- **桌面客户端 (`MailLite-OnlyIn-*`)**：提供 macOS (`macos-arm64.dmg` / `macos-x64.dmg`)、Windows (`windows-x64-setup.exe` / `windows-x64-portable.zip`) 与 Linux (`linux-amd64.deb` / `linux-amd64-portable.tar.gz`)，校验清单为 `SHA256SUMS-desktop.txt`。 / *Read-only desktop apps for macOS, Windows, and Linux; checksums in `SHA256SUMS-desktop.txt`.*
- **命令行单文件 (`maillite-onlyin-*`)**：无 CGO 纯静态单文件，源码与二进制均不含 SMTP 发信、在线翻译、外部推送与自更新模块，校验清单为 `SHA256SUMS.txt`。 / *Zero-CGO read-only server & CLI binaries verified via `SHA256SUMS.txt`.*

</details>
EOF
