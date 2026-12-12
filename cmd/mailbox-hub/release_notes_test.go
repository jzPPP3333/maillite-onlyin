package main

import (
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestFormatCLIReleaseNotes_BilingualAndDetails(t *testing.T) {
	cases := []struct {
		name string
		raw  string
	}{
		{
			name: "plain_no_emoji",
			raw:  "### 更新说明（简体中文）\n\n#### 新增与改进\n- **全量同步**：支持断点续传\n\n### What's New (English)\n\n#### Added & Changed\n- **Full Sync**: Resumable backfill\n\n<details>\n<summary>Package Guide</summary>\nHidden details\n</details>\n",
		},
		{
			name: "legacy_headings",
			raw:  "### 🇨🇳 更新说明（简体中文）\n\n#### 新增功能\n- **全量同步**：支持断点续传\n\n### 🌐 What's New (English)\n\n#### New Features\n- **Full Sync**: Resumable backfill\n\n<details>\n<summary>Package Guide</summary>\nHidden details\n</details>\n",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			t.Setenv("LC_ALL", "zh_CN.UTF-8")
			zhOut := formatCLIReleaseNotes(tc.raw)
			if !strings.Contains(zhOut, "全量同步") {
				t.Fatalf("expected Chinese notes in zh output, got: %q", zhOut)
			}
			if strings.Contains(zhOut, "What's New") || strings.Contains(zhOut, "<details>") {
				t.Fatalf("expected English and <details> stripped in zh output, got: %q", zhOut)
			}

			t.Setenv("LC_ALL", "en_US.UTF-8")
			enOut := formatCLIReleaseNotes(tc.raw)
			if !strings.Contains(enOut, "Resumable backfill") {
				t.Fatalf("expected English notes in en output, got: %q", enOut)
			}
			if strings.Contains(enOut, "更新说明") || strings.Contains(enOut, "<details>") {
				t.Fatalf("expected Chinese and <details> stripped in en output, got: %q", enOut)
			}
		})
	}
}

func TestFormatCLIReleaseNotes_PlainFallback(t *testing.T) {
	plain := "## Highlights\r\n- Fixed IMAP reconnect\r\n\r\n<details>extra</details>"
	got := formatCLIReleaseNotes(plain)
	want := "## Highlights\n- Fixed IMAP reconnect"
	if got != want {
		t.Fatalf("got %q, want %q", got, want)
	}
	if formatCLIReleaseNotes("   \n  ") != "" {
		t.Fatal("expected empty string for whitespace-only input")
	}
}

func TestExtractReleaseNotesScript(t *testing.T) {
	script := filepath.Join("..", "..", "scripts", "extract-release-notes.sh")
	out, err := exec.Command("sh", script, version).CombinedOutput()
	if err != nil {
		t.Fatalf("extract-release-notes.sh %s failed: %v\n%s", version, err, string(out))
	}
	s := string(out)
	if !strings.Contains(s, "### 更新说明（简体中文）") ||
		!strings.Contains(s, "### What's New (English)") ||
		!strings.Contains(s, "maillite-onlyin") ||
		!strings.Contains(s, "<details>") {
		t.Fatalf("unexpected %s extraction output:\n%s", version, s)
	}
}
