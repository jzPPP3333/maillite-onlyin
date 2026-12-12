# Changelog

本仓库记录 `MailLite OnlyIn`（独立纯收件与验证码提取版）的版本变更。

## [Unreleased]

---

## [v1.3.12] - 2026-12-12

### 更新说明（简体中文）

#### 新增与改进
- **全局隐私屏蔽模式**：支持在经典三栏（`/`）与 `/tg` 视图按 `Alt+P` 开启隐私屏蔽，按 `Alt+Shift+P` 在「全部内容」与「仅身份与验证码」间切换，覆盖账号、发件人、验证码、正文、附件预览与搜索结果。
- **自定义壁纸与外观调节**：新增 `/tg` 自定义壁纸、分栏接缝风格自动切换、消息气泡最大高度与始终全文展开选项，以及可拖拽调节栏宽与滚筒导航。
- **口令加密备份与同名邮箱区分**：支持邮箱配置与 `/tg` 分组的口令加密备份导出与导入；同名邮箱紧凑标签自动附加域名后缀以防混淆。
- **同步主仓库至 v1.3.12**：对齐 `MailLite v1.3.12` 全部只读收信、Outlook OAuth2 连通性与界面性能改进，保持物理移除 SMTP 发信、在线翻译、外部推送与自更新源码。

#### 问题修复
- **修复 `/tg` 切换会话与折叠跳动**：消除切会话时的暗色骨架屏闪烁、富文本折叠跳动、纯文本展开后收起按钮消失以及列表回弹问题。
- **优化侧栏收折与 macOS 顶栏表现**：修复侧栏收折时的右上角按钮跳动与滚筒抖动，并降低长列表场景的渲染开销。

### What's New (English)

#### Added & Changed
- **Global Privacy Masking**: Press `Alt+P` in `/` or `/tg` to toggle privacy masking and `Alt+Shift+P` to switch between full content and identity/OTP modes, synced across tabs.
- **Custom Wallpapers & `/tg` Layout Controls**: Added custom wallpapers, auto-switch seam styles, customizable message bubble height, always-expand toggle, and draggable pane resize handles.
- **Encrypted Backup & Compact Account Badges**: Added passphrase-encrypted backup export/import for accounts and `/tg` folders, plus domain suffixes on duplicate mailbox usernames.
- **Synced with MailLite v1.3.12**: Ported all read-only sync, Outlook OAuth2, and UI improvements through `v1.3.12` while keeping SMTP, translation, push, and self-update source files physically removed.

#### Fixed
- **Stabilized `/tg` Switching & Collapse Behavior**: Fixed dark skeleton flashes on chat switch, rich-mail collapse jumps, missing collapse buttons on expanded plain text, and scroll rebound.
- **Smoother Sidebar Transitions & macOS Topbar**: Fixed top-right button jumps and dock drum jitter during sidebar collapse, and reduced rendering overhead on long lists.

---

## [v1.3.8] - 2026-12-09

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
