# Changelog

本仓库记录 `MailLite OnlyIn`（独立纯收件与验证码提取版）的版本变更。

## [Unreleased]

---

## [v1.3.8] - 2026-12-09

### 🇨🇳 更新说明（简体中文）

#### 新增与改进
- **独立纯收件源码仓库初始化**：从 `MailLite` 拆分出 `maillite-onlyin` 独立代码库，物理移除全部 SMTP 发信、在线翻译、外部推送与自更新文件，默认 `go build` 与 `npm run build` 直接产出纯收件程序。
- **双视图只读收信与本地提码**：保留多邮箱 `IMAP IDLE` 只读同步（`BODY.PEEK[]`）、`/` 三栏与 `/tg` 对话双视图、国内外代理分流、图片/PDF 预览、5 秒撤销删除以及 `?redact=1` / `mhb_*` 脱敏接码接口。
- **三端桌面与单文件部署**：提供 Wails v3 桌面客户端（`MailLite OnlyIn`）、单文件 CLI（`maillite-onlyin`）、Homebrew Formula 与 Docker 镜像，内置 `strings` 零外联符号检查。

### 🌐 What's New (English)

#### Added & Changed
- **Standalone Read-Only Repository**: Split `maillite-onlyin` out of `MailLite` as a dedicated read-only codebase; source files for SMTP sending, online translation, Bark/Telegram push, and self-update are physically removed from the tree.
- **Dual Inbox Views & Local OTP API**: Includes multi-mailbox `IMAP IDLE` read-only sync (`BODY.PEEK[]`), `/` 3-pane and `/tg` chat views, split proxy routing, offline SVG brand icons, media preview, 5-second delete `Undo`, and `?redact=1` / `mhb_*` OTP endpoints.
- **Desktop & Single-Binary Packaging**: Ships Wails v3 desktop apps (`MailLite OnlyIn`), zero-CGO CLI binaries (`maillite-onlyin`), Homebrew Formula, and multi-arch Docker images with automated `strings` checks against non-IMAP outbound symbols.
