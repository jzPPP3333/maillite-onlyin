package notify

import (
	"context"
	"errors"
	"fmt"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"mailbox-hub/internal/store"
)

var errLiteNoOutbound = errors.New("当前运行的是 Lite 纯收件版，已物理移除外部推送模块")

// BarkConfig 保持结构体定义兼容（Lite 版不包含任何外部 HTTP 推送实现）
type BarkConfig struct {
	Enabled     bool
	ServerOrKey string
	OnlyOTP     bool
	AutoCopy    bool
	PublicURL   string
	ProxyURL    string
}

// TGBotConfig 保持结构体定义兼容（Lite 版不包含任何 Telegram API 连接逻辑）
type TGBotConfig struct {
	Enabled   bool
	BotToken  string
	ChatID    string
	OnlyOTP   bool
	PublicURL string
	ProxyURL  string
}

// NtfyConfig 保持结构体定义兼容（Lite 版不包含任何外部 NTFY 推送实现）
type NtfyConfig struct {
	Enabled  bool
	URL      string
	Token    string
	OnlyOTP  bool
	ProxyURL string
}

// WebhookConfig 保持结构体定义兼容（Lite 版不包含任何外部 Webhook 推送实现）
type WebhookConfig struct {
	Enabled  bool
	URL      string
	Secret   string
	OnlyOTP  bool
	ProxyURL string
}

// TGBotPoller 在 Lite 版中为空操作占位器，不启动任何外部轮询协程
type TGBotPoller struct{}

func NewTGBotPoller(_ *store.Store, _ func(globalProxy string) string) *TGBotPoller {
	return &TGBotPoller{}
}

func (p *TGBotPoller) Reload() {}
func (p *TGBotPoller) Stop()   {}

func ParseBarkTarget(_ string) (string, string, error) {
	return "", "", errLiteNoOutbound
}

func MaskBarkTarget(_ string) string { return "" }
func MaskBotToken(_ string) string   { return "" }

func SendBarkNotifications(_ context.Context, _ []store.MessageSummary, _ BarkConfig) error {
	return nil
}

func SendTelegramBotNotifications(_ context.Context, _ []store.MessageSummary, _ TGBotConfig) error {
	return nil
}

func SyncTelegramBotCommands(_ context.Context, _ TGBotConfig) error {
	return nil
}

func SendNtfyNotifications(_ context.Context, _ []store.MessageSummary, _ NtfyConfig) error {
	return nil
}

func SendWebhookNotifications(_ context.Context, _ []store.MessageSummary, _ WebhookConfig) error {
	return nil
}

// FormatAccountShortTag 生成简洁的接收账号标识前缀，如 [shop01@outlook.com]。
func FormatAccountShortTag(email, displayName string) string {
	label := strings.TrimSpace(email)
	if label == "" {
		label = strings.TrimSpace(displayName)
	}
	if label == "" {
		return ""
	}
	label = strings.Join(strings.Fields(label), " ")
	if idx := strings.LastIndex(label, "@"); idx > 0 {
		local := label[:idx]
		domain := label[idx:]
		if utf8.RuneCountInString(local) > 20 {
			local = string([]rune(local)[:20]) + "…"
		}
		label = local + domain
	}
	if utf8.RuneCountInString(label) > 40 {
		label = string([]rune(label)[:40]) + "…"
	}
	return "[" + label + "]"
}

func parseHHMM(raw string) (int, string, error) {
	s := strings.TrimSpace(raw)
	if s == "" {
		return 0, "", errors.New("时间不能为空")
	}
	parts := strings.Split(s, ":")
	if len(parts) != 2 {
		return 0, "", fmt.Errorf("时间格式无效 %q（应为 HH:MM）", raw)
	}
	hStr, mStr := strings.TrimSpace(parts[0]), strings.TrimSpace(parts[1])
	if hStr == "" || mStr == "" || len(hStr) > 2 || len(mStr) > 2 {
		return 0, "", fmt.Errorf("时间格式无效 %q（应为 HH:MM）", raw)
	}
	for _, ch := range hStr + mStr {
		if ch < '0' || ch > '9' {
			return 0, "", fmt.Errorf("时间格式无效 %q（应为 HH:MM）", raw)
		}
	}
	h, errH := strconv.Atoi(hStr)
	m, errM := strconv.Atoi(mStr)
	if errH != nil || errM != nil || h < 0 || h > 23 || m < 0 || m > 59 {
		return 0, "", fmt.Errorf("时间超出有效范围 %q（00:00~23:59）", raw)
	}
	return h*60 + m, fmt.Sprintf("%02d:%02d", h, m), nil
}

// NormalizeHHMM 校验并规范化 "HH:MM" 时间字符串。
func NormalizeHHMM(raw string) (string, error) {
	_, norm, err := parseHHMM(raw)
	return norm, err
}

// IsInQuietHours 判断给定时刻是否处于免打扰时段，精确支持同日与跨午夜区间。
func IsInQuietHours(now time.Time, enabled bool, startHHMM, endHHMM string) bool {
	if !enabled {
		return false
	}
	startMin, _, errS := parseHHMM(startHHMM)
	endMin, _, errE := parseHHMM(endHHMM)
	if errS != nil || errE != nil || startMin == endMin {
		return false
	}
	cur := now.Hour()*60 + now.Minute()
	if startMin < endMin {
		return cur >= startMin && cur < endMin
	}
	return cur >= startMin || cur < endMin
}
