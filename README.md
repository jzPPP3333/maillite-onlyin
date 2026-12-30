# MailLite OnlyIn（纯收件版）

<p align="left"><img src="web/public/icon.svg" width="72" height="72" alt="MailLite OnlyIn Logo" /></p>

<p align="left">
  <a href="https://github.com/jzPPP3333/maillite-onlyin/releases/latest"><img src="https://img.shields.io/github/v/release/jzPPP3333/maillite-onlyin?style=flat-square&label=Release&color=059669" alt="Release" /></a>
  <a href="https://github.com/jzPPP3333/maillite-onlyin/actions"><img src="https://img.shields.io/github/actions/workflow/status/jzPPP3333/maillite-onlyin/ci.yml?branch=main&style=flat-square&label=CI" alt="CI" /></a>
  <a href="https://github.com/jzPPP3333/maillite-onlyin/releases/latest"><img src="https://img.shields.io/badge/Desktop-macOS%20%7C%20Windows%20%7C%20Linux-059669?style=flat-square" alt="Desktop" /></a>
  <img src="https://img.shields.io/badge/Outbound-IMAP%20Only-10b981?style=flat-square" alt="IMAP Only" />
  <img src="https://img.shields.io/badge/Go-1.26%2B%20(CGO__ENABLED%3D0)-00ADD8?style=flat-square&logo=go&logoColor=white" alt="Pure Go" />
  <a href="LICENSE"><img src="https://img.shields.io/github/license/jzPPP3333/maillite-onlyin?style=flat-square&color=10b981" alt="License" /></a>
</p>

<p align="left"><strong>只收不发的本地多邮箱聚合收件与验证码提取工具 · 物理移除发信与第三方外联源码 · 纯 Go 单文件与三端桌面客户端</strong></p>

<p align="left">
  <strong>简体中文</strong> | <a href="README.en.md">English</a> &nbsp;·&nbsp;
  <a href="#仓库定位与零外联验证">零外联验证</a> · <a href="#主要功能">主要功能</a> · <a href="#快速开始">快速开始</a> · <a href="#验证码与查询-api">验证码 API</a> · <a href="#参数与环境变量">配置参考</a>
</p>

> **仓库合并与后续更新说明**：`MailLite OnlyIn` 后续版本将迁回主仓库 **[jzPPP3333/MailLite](https://github.com/jzPPP3333/MailLite)**，通过独立的 `onlyin-v*` 标签持续发布（不与完整版混发，编译产物保持零非 IMAP 外联并附带纯收件源码归档）。
> - **新安装与 CLI 升级**：执行 `curl -fsSL https://raw.githubusercontent.com/jzPPP3333/MailLite/main/install-onlyin.sh | sh`（原 `maillite-onlyin/main/install.sh` 已自动桥接至主仓最新 `onlyin-v*` 版本，并在主仓首个 `onlyin-v*` 发布前回退至本仓最新正式版）。
> - **桌面端与自动下载更新**：安装本仓 `v1.3.19` 过渡封版后，应用内自动更新与一键升级会自动切向主仓 `onlyin-v*`（支持 GitHub 官方源 SHA-256 验签自动下载与原地替换重启）；原有 `~/.mailbox-hub`（或便携目录 `data/`）邮箱与本地数据直接保留。
> - **Docker 容器**：主仓发布 `onlyin-v*` 时会同步推送 `ghcr.io/jzppp3333/maillite:onlyin` 与兼容镜像 `ghcr.io/jzppp3333/maillite-onlyin:latest`，现有容器可直接 `docker compose pull`。

`maillite-onlyin` 是从 [MailLite](https://github.com/jzPPP3333/MailLite) 独立拆分出来的**纯收件仓库**，专门面向只需要集中看信和自动化脚本接码、要求程序除连接用户配置的 IMAP 邮局外不具备任何发信或第三方外联能力的场景。

> 如果你需要日常双向收发邮件（SMTP 写信/回复/转发）、外文邮件中英互译、iOS Bark / Telegram 通知推送或原地自更新功能，请前往完整版主仓库：[jzPPP3333/MailLite](https://github.com/jzPPP3333/MailLite)。

### 从旧版 MailLite Lite 迁移与双版本共存

- **旧版 Lite 迁移**：卸载旧版 `MailLite Lite`（如 `v1.3.3`）并安装本仓库 `MailLite-OnlyIn-*`，原有 `~/.mailbox-hub` 邮箱与邮件自动继承。
- **与完整版共存**：两者可同时安装，但默认共用 `18888` 端口与 `~/.mailbox-hub`，**请勿双开默认版**；如需共存，任选其一改用便携版或修改端口与数据目录。

| `TeleMail` 只读对话视图（`/tg`） | 置顶验证码速递与脱敏接码审计（`Alt+I`） |
| :---: | :---: |
| ![只读多邮箱 TeleMail](docs/screenshots/lite-telemail-v1.3.1.webp) | ![验证码与接码审计](docs/screenshots/telemail-otp-bot-v1.3.1.webp) |

---

## 仓库定位与零外联验证

本仓库不是通过运行时配置隐藏写信按钮，而是直接从代码树中移除了 SMTP 发信（`net/smtp`）、在线翻译、Bark/Telegram 外部推送、TOTP 两步验证配置以及后台自更新源码。默认执行 `go build` 与 `npm run build` 即可直接编译纯收件程序，无需附加任何编译标签。

下载发行二进制或自行编译后，可以用 `strings` 核对可执行文件中是否存在非 IMAP 外联模块符号：

```bash
strings ./bin/maillite-onlyin | grep -E "(translate\.google|api\.telegram\.org|api\.day\.app|net/smtp)" || echo "CLEAN: 未检出非 IMAP 外联模块符号"
```

---

## 主要功能

- **多邮箱只读同步与历史回填**：使用 `IMAP IDLE` 与 `BODY.PEEK[]` 只读拉取收件箱、已发送与垃圾箱邮件，不会改动原邮局未读状态；支持按批次倒序补拉老邮件并在新验证码到达时优先让路。
- **双视图看信界面（`/` 与 `/tg`）**：提供按发件人归并的 `TeleMail` 对话流（`/tg`，首次打开默认进入）与传统三栏列表（`/`）；内置 26 种离线矢量品牌头像、76px 紧凑媒体缩略图、图片/PDF 预览灯箱、`.eml` 原信导出与 5 秒 `Undo` 撤销删除。
- **跨平台 Wails v3 桌面端**：支持 `Local`（内置 Go 收信内核）、`Attach`（复用本机已有服务）与 `Remote`（连接 NAS 或服务器实例）三种模式，提供菜单栏托盘一键复制最新验证码与三端系统通知。
- **本地正则提码与脱敏 API**：不接入大模型 SDK，无遥测上报；支持生成只读 `mht_*` 令牌（`?redact=1` 不返回邮件正文）以及限定单邮箱/域名的 `mhb_*` 零正文子 Bot 令牌（`/api/bot/v1/*`），在内存中保留最近 50 条调用审计记录。
- **国内外连接分流与单号独立代理**：海外邮局默认走 HTTP/SOCKS5 代理，国内邮局默认直连并兼容网易 `IMAP ID` 与腾讯非标准响应；绑定独立代理的账号在代理不可用时直接阻断连接，不回退本机直连。

---

## 快速开始

### 1. 桌面客户端（GUI）

在 [GitHub Releases](https://github.com/jzPPP3333/maillite-onlyin/releases/latest) 按操作系统下载 `MailLite-OnlyIn-*` 安装包：

| 操作系统 | 安装包文件名 | 说明 |
| --- | --- | --- |
| **macOS**（11.0+） | `MailLite-OnlyIn-*-macos-arm64.dmg`（Apple Silicon）<br/>`MailLite-OnlyIn-*-macos-x64.dmg`（Intel） | 拖入 `Applications`；首次打开如遇未签名提示，运行 `xattr -cr "/Applications/MailLite OnlyIn.app"` |
| **Windows**（10/11 x64） | `MailLite-OnlyIn-*-windows-x64-setup.exe`（安装版）<br/>`MailLite-OnlyIn-*-windows-x64-portable.zip`（便携版） | 安装版可自选目录；便携版数据全部保存在程序同级 `./data/` 目录 |
| **Linux**（x86_64） | `MailLite-OnlyIn-*-linux-amd64.deb`（Debian / Ubuntu）<br/>`MailLite-OnlyIn-*-linux-amd64-portable.tar.gz`（便携版） | Ubuntu 24.04+ 运行 `sudo apt install ./MailLite-OnlyIn-*.deb` 可自动安装依赖 |

### 2. 命令行单文件 / 后台服务

```bash
# 一键安装脚本（macOS / Linux，校验 SHA256SUMS.txt）
curl -fsSL https://raw.githubusercontent.com/jzPPP3333/maillite-onlyin/main/install.sh | sh
maillite-onlyin serve --open

# Homebrew（macOS & Linuxbrew）
brew tap jzPPP3333/onlyin https://github.com/jzPPP3333/maillite-onlyin
brew install maillite-onlyin
brew services start maillite-onlyin
```

手动下载压缩包直接运行：
```bash
tar -xzf maillite-onlyin-v1.3.19-darwin-arm64.tar.gz && chmod +x maillite-onlyin-darwin-arm64
xattr -cr maillite-onlyin-darwin-arm64
./maillite-onlyin-darwin-arm64 serve --open
```

### 3. Docker / NAS 部署（`amd64` + `arm64`）

```bash
docker run -d --name maillite-onlyin --restart unless-stopped -p 18888:18888 \
  -e TZ=Asia/Shanghai -e MAILBOX_ACCESS_PIN="你的口令" -v ./onlyin-data:/data ghcr.io/jzppp3333/maillite-onlyin:latest

# 或使用 Docker Compose
MAILBOX_ACCESS_PIN="你的口令" docker compose up -d
```

### 4. 从源码编译（需 Node.js 20+ 与 Go 1.26+）

```bash
make build          # 构建前端与纯 Go 单文件 bin/maillite-onlyin，并自动执行零外联符号检查
make test           # 运行前端单测与 Go -race 竞态测试
make desktop-dmg    # 构建 macOS MailLite OnlyIn.app 与 .dmg 安装包
```

---

## 验证码与查询 API

在 `/tg` 置顶的「验证码速递 Bot」右侧打开「接码连接与审计」（`Alt+I`）抽屉即可生成只读 `mht_*` 令牌或限定邮箱范围的 `mhb_*` 子 Bot 令牌：

```bash
# 1. 只读令牌 + redact=1（服务端剔除摘要与正文，仅返回验证码、确认链接与信封头）
curl -s -H "Authorization: Bearer mht_your_readonly_token" \
  "http://127.0.0.1:18888/api/v1/otp/latest?to=dev@example.com&sender=github&after_id=120&wait=25s&redact=1"

# 2. 限定域名的子 Bot 零正文接口（不读取邮件主题、正文与附件，consume=1 原子领码防重）
curl -s -H "Authorization: Bearer mhb_your_sub_bot_token" \
  "http://127.0.0.1:18888/api/bot/v1/otp/wait?to=reg%2B01@catchall.dev&platform=github&wait=25s&consume=1"
```

---

## 参数与环境变量

| `serve` 参数 / 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `--host` / `--port` | `0.0.0.0` / `18888` | 监听地址与端口（默认启用本机回环校验，局域网或反代访问需开启局域网开关或加 `--require-auth`） |
| `--data-dir` | `~/.mailbox-hub` | 本地加密 SQLite 数据库、主密钥与附件缓存目录 |
| `--require-auth` | `false` | 对所有请求强制要求访问口令（Docker 默认开启） |
| `MAILBOX_ACCESS_PIN` | 空 | 初始访问口令（配合 `--require-auth` 或 Docker 必填） |
| `MAILBOX_MASTER_KEY` | 自动生成 | 自定义 `AES-256-GCM` 主密钥（未设置时保存在系统钥匙串或 `0600` `.master.key`） |
| `HTTP_PROXY` / `ALL_PROXY` | 空 | 默认海外邮局代理地址（也可在网页设置中按邮局分流配置） |

## 开源协议

基于 [MIT License](LICENSE) 发布。
