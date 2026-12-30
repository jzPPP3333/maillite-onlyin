# Changelog

本仓库记录 `MailLite OnlyIn`（纯收件与验证码提取版）的版本变更。

## [Unreleased]

---

## [v1.3.19] - 2026-12-30

### 更新说明（简体中文）

#### 新增与改进
- **对齐 MailLite v1.3.23 纯收件内核**：同步 Microsoft Graph 增量收信、Google 与 Microsoft 原生 OAuth2 只读授权、批量错峰验活与无痕快查模式。
- **搜索增强与只读分享**：支持附件文件名检索、`from:` / `to:` / `has:` / `is:` / `after:` / `filename:` 算子、RE2 正则匹配、常用搜索保存、单账号代理媒体防追踪与 `/s#token` 免密只读分享。
- **桌面端内存治理与日志诊断**：新增视图菜单「释放内存」（`Cmd/Ctrl+Shift+M`）、离屏两级休眠、缓存字节预算、本地轮转脱敏日志与原生诊断导出。
- **交互与性能改进**：优化 `/tg` 与经典三栏会话切换响应，补齐气泡与时间流可点击完整时间戳、后台垃圾箱轻量 `STATUS` 探测及 `.mlbak` 备份防覆盖保护。
- **后续版本迁回主仓并支持官方源自动下载**：接入 GitHub 官方源（`jzPPP3333/MailLite` `onlyin-v*`）SHA-256 验签自动下载、后台暂存与原地自更新，不接入第三方镜像。

### What's New (English)

#### Added & Changed
- **Aligned with MailLite v1.3.23 Core**: Synced Microsoft Graph incremental inbox sync, read-only Google and Microsoft OAuth2 flows, staggered bulk verification, and zero-disk ephemeral inbox checks.
- **Search Operators & Read-Only Shares**: Added attachment filename search, `from:` / `to:` / `has:` / `is:` / `after:` / `filename:` operators, RE2 regex matching, saved searches, per-account media proxy stripping, and `/s#token` read-only share links.
- **Desktop Memory Control & Local Diagnostics**: Added the "Release Memory" menu action (`Cmd/Ctrl+Shift+M`), two-stage idle WebView hibernation, byte-budgeted caches, local rotated masked logs, and native desktop log export.
- **UI & Sync Performance**: Speeded up `/tg` and classic pane switching, added click-to-expand full timestamps, lightweight background spam `STATUS` polling, and `.mlbak` overwrite protection.
- **Main Repo Transition & Auto-Download Updates**: Enabled SHA-256 verified auto-download, background staging, and in-place self-update from GitHub Official (`onlyin-v*` on `jzPPP3333/MailLite`), preserving local `~/.mailbox-hub` data.

---

## [v1.3.18] - 2026-12-23

### 更新说明（简体中文）

#### 新增与改进
- **独立纯收件源码仓库初始化**：从 `MailLite` 拆分出 `maillite-onlyin` 独立代码库，物理移除全部 SMTP 发信、在线翻译、外部推送与自更新文件，默认 `go build` 与 `npm run build` 直接产出纯收件程序。
- **双视图只读收信与本地提码**：保留多邮箱 `IMAP IDLE` 只读同步（`BODY.PEEK[]`）、`/` 三栏与 `/tg` 对话双视图、国内外代理分流、图片/PDF 预览、5 秒撤销删除以及 `?redact=1` / `mhb_*` 脱敏接码接口。
- **三端桌面与单文件部署**：提供 Wails v3 桌面客户端（`MailLite OnlyIn`）、单文件 CLI（`maillite-onlyin`）、Homebrew Formula 与 Docker 镜像，内置 `strings` 零外联符号检查。

### What's New (English)

#### Added & Changed
- **Standalone Read-Only Repository**: Split `maillite-onlyin` out of `MailLite` as a dedicated read-only codebase; source files for SMTP sending, online translation, Bark/Telegram push, and self-update are physically removed from the tree.
- **Dual Inbox Views & Local OTP API**: Includes multi-mailbox `IMAP IDLE` read-only sync (`BODY.PEEK[]`), `/` 3-pane and `/tg` chat views, split proxy routing, offline SVG brand icons, media preview, 5-second delete `Undo`, and `?redact=1` / `mhb_*` OTP endpoints.
- **Desktop & Single-Binary Packaging**: Ships Wails v3 desktop apps (`MailLite OnlyIn`), zero-CGO CLI binaries (`maillite-onlyin`), Homebrew Formula, and multi-arch Docker images with automated `strings` checks against non-IMAP outbound symbols.
