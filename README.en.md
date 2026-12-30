# MailLite OnlyIn (Read-Only Inbox)

<p align="left"><img src="web/public/icon.svg" width="72" height="72" alt="MailLite OnlyIn Logo" /></p>

<p align="left">
  <a href="https://github.com/jzPPP3333/maillite-onlyin/releases/latest"><img src="https://img.shields.io/github/v/release/jzPPP3333/maillite-onlyin?style=flat-square&label=Release&color=059669" alt="Release" /></a>
  <a href="https://github.com/jzPPP3333/maillite-onlyin/actions"><img src="https://img.shields.io/github/actions/workflow/status/jzPPP3333/maillite-onlyin/ci.yml?branch=main&style=flat-square&label=CI" alt="CI" /></a>
  <a href="https://github.com/jzPPP3333/maillite-onlyin/releases/latest"><img src="https://img.shields.io/badge/Desktop-macOS%20%7C%20Windows%20%7C%20Linux-059669?style=flat-square" alt="Desktop" /></a>
  <img src="https://img.shields.io/badge/Outbound-IMAP%20Only-10b981?style=flat-square" alt="IMAP Only" />
  <img src="https://img.shields.io/badge/Go-1.26%2B%20(CGO__ENABLED%3D0)-00ADD8?style=flat-square&logo=go&logoColor=white" alt="Pure Go" />
  <a href="LICENSE"><img src="https://img.shields.io/github/license/jzPPP3333/maillite-onlyin?style=flat-square&color=10b981" alt="License" /></a>
</p>

<p align="left"><strong>Local read-only multi-mailbox IMAP aggregator &amp; OTP hub · No SMTP, push, or translation outbound code · Pure Go binary &amp; desktop app</strong></p>

<p align="left">
  <strong>English</strong> | <a href="README.md">简体中文</a> &nbsp;·&nbsp;
  <a href="#zero-outbound-verification">Verification</a> · <a href="#features">Features</a> · <a href="#quick-start">Quick Start</a> · <a href="#otp-and-query-api">OTP API</a> · <a href="#configuration">Configuration</a>
</p>

> **Repository Consolidation Notice**: Future `MailLite OnlyIn` releases will move back to **[jzPPP3333/MailLite](https://github.com/jzPPP3333/MailLite)** under independent `onlyin-v*` release tags (keeping zero non-IMAP outbound symbols and stripped read-only source archives).
> - **CLI Install & Upgrade**: Run `curl -fsSL https://raw.githubusercontent.com/jzPPP3333/MailLite/main/install-onlyin.sh | sh` (the existing `maillite-onlyin/main/install.sh` URL automatically bridges to the latest `onlyin-v*` release and falls back to this repository until the first `onlyin-v*` tag is published).
> - **Desktop & Automatic Updates**: After upgrading to this `v1.3.19` transition release, in-app update checks and verified auto-download self-updates switch automatically to `onlyin-v*` tags on `jzPPP3333/MailLite`; existing `~/.mailbox-hub` (or portable `data/`) accounts and messages remain intact.
> - **Docker**: `onlyin-v*` releases publish both `ghcr.io/jzppp3333/maillite:onlyin` and the backward-compatible `ghcr.io/jzppp3333/maillite-onlyin:latest` image.

`maillite-onlyin` is the standalone **read-only inbox repository** split from [MailLite](https://github.com/jzPPP3333/MailLite). It is intended for users who only need multi-account IMAP reading and automated OTP extraction, where the executable must connect exclusively to user-configured IMAP servers.

> Looking for two-way SMTP compose/reply/forward, `zh-CN ⇄ en` translation, iOS Bark / Telegram notifications, or verified in-place self-update? Use the full repository at [jzPPP3333/MailLite](https://github.com/jzPPP3333/MailLite).

### Migrating from Legacy MailLite Lite & Coexistence

- **Legacy Lite migration**: Uninstall older `MailLite Lite` builds (such as `v1.3.3`) and install `MailLite-OnlyIn-*` here; `~/.mailbox-hub` data carries over automatically.
- **Coexistence with Full**: Both can be installed together, but share port `18888` and `~/.mailbox-hub` by default. Use the portable package or a separate port/data dir to run both.

| Read-Only `TeleMail` Chat View (`/tg`) | Pinned OTP Bot & Audit Drawer (`Alt+I`) |
| :---: | :---: |
| ![Read-Only TeleMail](docs/screenshots/lite-telemail-en-v1.3.1.webp) | ![OTP Bot & Audit Drawer](docs/screenshots/telemail-otp-bot-en-v1.3.1.webp) |

---

## Zero-Outbound Verification

Instead of hiding compose buttons behind runtime flags, this repository physically omits all source files for SMTP sending (`net/smtp`), online translation, Bark/Telegram push notifications, TOTP 2FA setup, and background self-updates. Running standard `go build` and `npm run build` produces the read-only binary directly without extra build tags.

You can audit any built or downloaded binary with `strings`:

```bash
strings ./bin/maillite-onlyin | grep -E "(translate\.google|api\.telegram\.org|api\.day\.app|net/smtp)" || echo "CLEAN: no non-IMAP outbound module symbols"
```

---

## Features

- **Read-only IMAP IDLE & history backfill**: Syncs `Inbox`, `Sent`, and `Spam` via `BODY.PEEK[]` without marking mail as read on the origin server; backfills older mail in batches and yields priority when new OTP messages arrive.
- **Two inbox views (`/` and `/tg`)**: Includes sender-grouped `TeleMail` threads (`/tg`, default on first visit) and a 3-pane list (`/`), with 26 offline SVG brand icons, 76px media thumbnails, Image/PDF preview, `.eml` export, and 5-second `Undo`.
- **Cross-platform Wails v3 desktop client**: Switch between `Local` (embedded Go engine), `Attach` (reuse a local daemon), and `Remote` (connect to a NAS/Docker instance), with tray unread dots, one-click OTP copy, and native OS notifications.
- **Local regex OTP & redacted APIs**: No LLM SDKs and no telemetry; issue read-only `mht_*` tokens (`?redact=1` omits body text) or mailbox-scoped `mhb_*` zero-content sub-bot tokens (`/api/bot/v1/*`) with a 50-entry RAM-only audit log.
- **Split proxy routing & fail-closed custom proxies**: Routes international providers via HTTP/SOCKS5 proxy while Chinese providers connect `DIRECT` (`IMAP ID` supported); custom per-account proxies fail closed on error without falling back to direct.

---

## Quick Start

### 1. Desktop App (GUI)

Download `MailLite-OnlyIn-*` installers from [GitHub Releases](https://github.com/jzPPP3333/maillite-onlyin/releases/latest):

| Platform | Package Files | Notes |
| --- | --- | --- |
| **macOS** (11.0+) | `MailLite-OnlyIn-*-macos-arm64.dmg` (Apple Silicon)<br/>`MailLite-OnlyIn-*-macos-x64.dmg` (Intel) | Drag into `Applications`; if Gatekeeper blocks first launch, run `xattr -cr "/Applications/MailLite OnlyIn.app"` |
| **Windows** (10/11 x64) | `MailLite-OnlyIn-*-windows-x64-setup.exe` (Installer)<br/>`MailLite-OnlyIn-*-windows-x64-portable.zip` (Portable) | Portable edition stores all files in `./data/` next to the executable |
| **Linux** (x86_64) | `MailLite-OnlyIn-*-linux-amd64.deb` (Debian / Ubuntu)<br/>`MailLite-OnlyIn-*-linux-amd64-portable.tar.gz` (Portable) | On Ubuntu 24.04+, `sudo apt install ./MailLite-OnlyIn-*.deb` installs dependencies automatically |

### 2. Single-Binary CLI / Background Service

```bash
# One-line installer (macOS & Linux · verifies SHA256SUMS.txt)
curl -fsSL https://raw.githubusercontent.com/jzPPP3333/maillite-onlyin/main/install.sh | sh
maillite-onlyin serve --open

# Homebrew (macOS & Linuxbrew)
brew tap jzPPP3333/onlyin https://github.com/jzPPP3333/maillite-onlyin
brew install maillite-onlyin
brew services start maillite-onlyin
```

Manual archive download:
```bash
tar -xzf maillite-onlyin-v1.3.19-darwin-arm64.tar.gz && chmod +x maillite-onlyin-darwin-arm64
xattr -cr maillite-onlyin-darwin-arm64
./maillite-onlyin-darwin-arm64 serve --open
```

### 3. Docker / NAS (`amd64` + `arm64`)

```bash
docker run -d --name maillite-onlyin --restart unless-stopped -p 18888:18888 \
  -e TZ=UTC -e MAILBOX_ACCESS_PIN="your-passcode" -v ./onlyin-data:/data ghcr.io/jzppp3333/maillite-onlyin:latest

# Or via Docker Compose
MAILBOX_ACCESS_PIN="your-passcode" docker compose up -d
```

### 4. Build from Source (Node.js 20+ & Go 1.26+)

```bash
make build          # Build frontend + pure-Go bin/maillite-onlyin and run zero-outbound symbol audit
make test           # Run frontend unit tests and Go -race test suite
make desktop-dmg    # Build macOS MailLite OnlyIn.app and .dmg installer
```

---

## OTP and Query API

Open the `Connect & Audit` (`Alt+I`) drawer inside the pinned **OTP Bot** in `/tg` to create a read-only `mht_*` token or a scoped `mhb_*` sub-bot token:

```bash
# 1. Read-only token with redact=1 (strips body & snippet on the server)
curl -s -H "Authorization: Bearer mht_your_readonly_token" \
  "http://127.0.0.1:18888/api/v1/otp/latest?to=dev@example.com&sender=github&after_id=120&wait=25s&redact=1"

# 2. Scoped sub-bot zero-content endpoint (never reads subjects, bodies, or attachments; consume=1 claims atomically)
curl -s -H "Authorization: Bearer mhb_your_sub_bot_token" \
  "http://127.0.0.1:18888/api/bot/v1/otp/wait?to=reg%2B01@catchall.dev&platform=github&wait=25s&consume=1"
```

---

## Configuration

| Flag / Variable | Default | Description |
| --- | --- | --- |
| `--host` / `--port` | `0.0.0.0` / `18888` | Bind address and port (loopback guard enabled by default; LAN/proxy access requires LAN toggle or `--require-auth`) |
| `--data-dir` | `~/.mailbox-hub` | Directory for encrypted SQLite DB, master key, and attachment cache |
| `--require-auth` | `false` | Require access PIN on all requests (enabled by default in Docker) |
| `MAILBOX_ACCESS_PIN` | empty | Initial access PIN (required with `--require-auth` and Docker) |
| `MAILBOX_MASTER_KEY` | auto | Custom `AES-256-GCM` master key (stored in OS keychain or `0600` `.master.key` when unset) |
| `HTTP_PROXY` / `ALL_PROXY` | empty | Default proxy URL for international IMAP servers (also configurable in Web Settings) |

## License

Released under the [MIT License](LICENSE).
