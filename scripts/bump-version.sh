#!/bin/sh
# Sync MailLite OnlyIn semantic version across Go binary, Makefile, Dockerfile, Web metadata & docs.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"
cd "$ROOT_DIR"

REPO="${MAILLITE_ONLYIN_REPO:-jzPPP3333/maillite-onlyin}"
DRY_RUN=0
MODE=""
TARGET_ARG=""

while [ $# -gt 0 ]; do
  case "$1" in
    -n|--dry-run) DRY_RUN=1; shift ;;
    -c|--check) MODE="check"; shift ;;
    --sync-formula)
      MODE="sync-formula"
      if [ $# -ge 2 ] && [ "${2#-}" = "$2" ]; then
        TARGET_ARG="$2"; shift 2
      else
        shift
      fi
      ;;
    -h|--help)
      echo "Usage: ./scripts/bump-version.sh <patch|minor|major|vX.Y.Z|--check|--sync-formula>"
      exit 0
      ;;
    *) TARGET_ARG="$1"; shift ;;
  esac
done

read_current_tag() {
  sed -n 's/^var version = "\(v[^"]*\)"/\1/p' cmd/mailbox-hub/main.go | head -n 1
}

CURRENT_TAG="$(read_current_tag)"
CURRENT_VER="${CURRENT_TAG#v}"

validate_semver() {
  if ! printf '%s\n' "$1" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$'; then
    echo "Error: invalid SemVer '$1'" >&2
    exit 1
  fi
}

check_consistency() {
  status=0
  echo "==> Source of truth (cmd/mailbox-hub/main.go): ${CURRENT_TAG}"
  check_item() {
    if [ "$2" = "$3" ]; then
      printf "  [OK]   %-34s %s\n" "${4:-$1}" "$2"
    else
      printf "  [DIFF] %-34s actual='%s' expected='%s'\n" "${4:-$1}" "$2" "$3" >&2
      status=1
    fi
  }
  cfg_ver="$(sed -n 's/^var Version = "\(v[^"]*\)"/\1/p' internal/config/config.go | head -n 1)"
  desk_ver="$(sed -n 's/^var version = "\(v[^"]*\)"/\1/p' desktop/main.go | head -n 1)"
  mk_ver="$(sed -n 's/^VERSION[[:space:]]*?=[[:space:]]*\([^[:space:]]*\)/\1/p' Makefile | head -n 1)"
  dk_ver="$(sed -n 's/^ARG VERSION=\([^[:space:]]*\)/\1/p' Dockerfile | head -n 1)"
  pkg_ver="$(sed -n '1,10s/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' web/package.json | head -n 1)"
  lock_root="$(sed -n '1,6s/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' web/package-lock.json | head -n 1)"
  lock_pkg="$(sed -n '7,14s/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' web/package-lock.json | head -n 1)"
  rm_zh_ver="$(sed -n 's/.*maillite-onlyin-\(v[0-9][^[:space:]]*\)-darwin-arm64\.tar\.gz.*/\1/p' README.md | head -n 1)"
  rm_en_ver="$(sed -n 's/.*maillite-onlyin-\(v[0-9][^[:space:]]*\)-darwin-arm64\.tar\.gz.*/\1/p' README.en.md | head -n 1)"
  inst_ver="$(sed -n 's/.*--version \(v[0-9][0-9A-Za-z.-]*\).*/\1/p; s/.*(e\.g\. \(v[0-9][0-9A-Za-z.-]*\)).*/\1/p' install.sh | sort -u | tr '\n' ' ' | sed 's/[[:space:]]*$//')"

  check_item "internal/config/config.go" "$cfg_ver" "$CURRENT_TAG"
  check_item "desktop/main.go" "$desk_ver" "$CURRENT_TAG"
  check_item "Makefile" "$mk_ver" "$CURRENT_TAG"
  check_item "Dockerfile" "$dk_ver" "$CURRENT_TAG"
  check_item "web/package.json" "$pkg_ver" "$CURRENT_VER"
  check_item "web/package-lock.json" "$lock_root" "$CURRENT_VER" "web/package-lock.json#root"
  check_item "web/package-lock.json" "$lock_pkg" "$CURRENT_VER" "web/package-lock.json#packages"
  check_item "README.md" "$rm_zh_ver" "$CURRENT_TAG"
  check_item "README.en.md" "$rm_en_ver" "$CURRENT_TAG"
  check_item "install.sh" "$inst_ver" "$CURRENT_TAG" "install.sh (examples)"
  if [ -f Formula/maillite-onlyin.rb ]; then
    fm_ver="$(sed -n 's/^[[:space:]]*version "\([^"]*\)".*/\1/p' Formula/maillite-onlyin.rb | head -n 1)"
    if [ "$fm_ver" = "$CURRENT_VER" ]; then
      printf "  [OK]   %-34s %s\n" "Formula/maillite-onlyin.rb" "$fm_ver"
    else
      printf "  [INFO] %-34s Formula=%s (run --sync-formula after GitHub Release %s is live)\n" \
        "Formula/maillite-onlyin.rb" "$fm_ver" "$CURRENT_TAG"
    fi
  fi
  return "$status"
}

if [ "$MODE" = "check" ]; then
  check_consistency
  exit $?
fi

if [ "$MODE" = "sync-formula" ]; then
  raw="${TARGET_ARG:-$CURRENT_TAG}"
  case "$raw" in v*) f_tag="$raw" ;; *) f_tag="v${raw}" ;; esac
  validate_semver "${f_tag#v}"
  if [ -f "dist/SHA256SUMS.txt" ] && grep -q "maillite-onlyin-${f_tag}-" "dist/SHA256SUMS.txt"; then
    sh ./scripts/render-homebrew-formula.sh "$f_tag" "dist/SHA256SUMS.txt" Formula
    exit 0
  fi
  sums_url="https://github.com/${REPO}/releases/download/${f_tag}/SHA256SUMS.txt"
  tmp_dir="$(mktemp -d -t maillite-onlyin-sums)"
  trap 'if [ -d "${HOME:-}/.Trash" ]; then mv "$tmp_dir" "${HOME}/.Trash/maillite_onlyin_sums_$$_$(date +%s)" 2>/dev/null || true; fi' EXIT INT TERM
  curl -fsSL --retry 3 "$sums_url" -o "${tmp_dir}/SHA256SUMS.txt"
  sh ./scripts/render-homebrew-formula.sh "$f_tag" "${tmp_dir}/SHA256SUMS.txt" Formula
  exit 0
fi

[ -n "$TARGET_ARG" ] || { echo "Error: missing version argument" >&2; exit 1; }
BASE_CORE="${CURRENT_VER%%-*}"
MAJOR="$(printf '%s' "$BASE_CORE" | cut -d. -f1)"
MINOR="$(printf '%s' "$BASE_CORE" | cut -d. -f2)"
PATCH="$(printf '%s' "$BASE_CORE" | cut -d. -f3)"

case "$TARGET_ARG" in
  patch) NEW_VER="${MAJOR}.${MINOR}.$((PATCH + 1))" ;;
  minor) NEW_VER="${MAJOR}.$((MINOR + 1)).0" ;;
  major) NEW_VER="$((MAJOR + 1)).0.0" ;;
  v*) NEW_VER="${TARGET_ARG#v}"; validate_semver "$NEW_VER" ;;
  *) NEW_VER="$TARGET_ARG"; validate_semver "$NEW_VER" ;;
esac
NEW_TAG="v${NEW_VER}"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "==> Dry run: ${CURRENT_TAG} -> ${NEW_TAG}"
  exit 0
fi

rewrite_file() {
  file="$1"; script="$2"
  tmp_file="$(mktemp "${file}.tmp.XXXXXX")"
  cp -p "$file" "$tmp_file"
  awk -v tag="$NEW_TAG" -v ver="$NEW_VER" "$script" "$file" > "$tmp_file"
  mv "$tmp_file" "$file"
}

rewrite_file "cmd/mailbox-hub/main.go" '/^var version = "v[^"]*"$/ { $0 = "var version = \"" tag "\"" } { print }'
rewrite_file "internal/config/config.go" '/^var Version = "v[^"]*"$/ { $0 = "var Version = \"" tag "\"" } { print }'
rewrite_file "desktop/main.go" '/^var version = "v[^"]*"$/ { $0 = "var version = \"" tag "\"" } { print }'
rewrite_file "Makefile" '/^VERSION[[:space:]]*\?=[[:space:]]*v[^[:space:]]*$/ { $0 = "VERSION     ?= " tag } { print }'
rewrite_file "Dockerfile" '/^ARG VERSION=v[^[:space:]]*$/ { $0 = "ARG VERSION=" tag } { print }'
rewrite_file "web/package.json" 'NR <= 10 && /^[[:space:]]*"version":[[:space:]]*"[^"]*"/ { sub(/"version":[[:space:]]*"[^"]*"/, "\"version\": \"" ver "\"") } { print }'
rewrite_file "web/package-lock.json" 'NR <= 14 && /^[[:space:]]*"version":[[:space:]]*"[^"]*"/ { sub(/"version":[[:space:]]*"[^"]*"/, "\"version\": \"" ver "\"") } { print }'
rewrite_file "README.md" '/maillite-onlyin-v[0-9][^[:space:]]*-darwin-arm64\.tar\.gz/ { gsub(/maillite-onlyin-v[0-9][^[:space:]]*-darwin-arm64\.tar\.gz/, "maillite-onlyin-" tag "-darwin-arm64.tar.gz") } { print }'
rewrite_file "README.en.md" '/maillite-onlyin-v[0-9][^[:space:]]*-darwin-arm64\.tar\.gz/ { gsub(/maillite-onlyin-v[0-9][^[:space:]]*-darwin-arm64\.tar\.gz/, "maillite-onlyin-" tag "-darwin-arm64.tar.gz") } { print }'
rewrite_file "install.sh" '/--version v[0-9][0-9A-Za-z.-]*/ { gsub(/--version v[0-9][0-9A-Za-z.-]*/, "--version " tag) } /\(e\.g\. v[0-9][0-9A-Za-z.-]*\)/ { gsub(/\(e\.g\. v[0-9][0-9A-Za-z.-]*\)/, "(e.g. " tag ")") } { print }'

# Automatically stamp [Unreleased] in CHANGELOG.md with the new release tag & date if not already present
if [ -f "CHANGELOG.md" ] && ! grep -Fq "## [${NEW_TAG}]" "CHANGELOG.md"; then
  REL_DATE="$(date +%Y-%m-%d)"
  cl_tmp="$(mktemp "CHANGELOG.md.tmp.XXXXXX")"
  cp -p "CHANGELOG.md" "$cl_tmp"
  if awk -v tag="$NEW_TAG" -v dt="$REL_DATE" '
    /^## \[Unreleased\]/ && !stamped {
      print "## [Unreleased]"
      print ""
      print "---"
      print ""
      print "## [" tag "] - " dt
      stamped = 1
      next
    }
    { print }
  ' "CHANGELOG.md" > "$cl_tmp"; then
    mv "$cl_tmp" "CHANGELOG.md"
  else
    rm -f "$cl_tmp"
    exit 1
  fi
  echo "  [STAMP]  CHANGELOG.md                       ## [${NEW_TAG}] - ${REL_DATE}"
fi

CURRENT_TAG="$(read_current_tag)"
CURRENT_VER="${CURRENT_TAG#v}"
check_consistency

cat <<EOF

==> Next steps to cut standalone maillite-onlyin release ${NEW_TAG}:
  1. make test && make build
  2. git add -A && git commit -m "chore(release): bump version to ${NEW_TAG}"
  3. git tag ${NEW_TAG} && git push origin main ${NEW_TAG}
  4. Wait for GitHub Actions Release workflow to finish, then refresh Homebrew Formula:
     ./scripts/bump-version.sh --sync-formula ${NEW_TAG}
EOF
