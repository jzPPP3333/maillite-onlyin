class MailliteOnlyin < Formula
  desc "Read-only multi-mailbox IMAP inbox & local OTP hub (Zero non-IMAP outbound code)"
  homepage "https://github.com/jzPPP3333/maillite-onlyin"
  version "1.3.12"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.12/maillite-onlyin-v1.3.12-darwin-arm64.tar.gz"
      sha256 "6a23e6c5ef4559df1fbf459e8c2ac70b5436a6e099440cf80d6dbe664269e289"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.12/maillite-onlyin-v1.3.12-darwin-amd64.tar.gz"
      sha256 "3d3a2629f39267a6a312f0eb65edcf3fc11ae5b61c44221127ea53c47cf1a9c3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.12/maillite-onlyin-v1.3.12-linux-arm64.tar.gz"
      sha256 "7653b1147f6b7848632e3f034b46976613abbc5eefb757856fda3038ead7e04a"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.12/maillite-onlyin-v1.3.12-linux-amd64.tar.gz"
      sha256 "1551d526908243aff00e5f9426eb0cf81018d6a797c4f6b9eaa3893d0f8b570a"
    end
  end

  def install
    target = Dir["maillite-onlyin-*"].first
    bin.install target => "maillite-onlyin"
  end

  service do
    run [opt_bin/"maillite-onlyin", "serve"]
    keep_alive true
    log_path var/"log/maillite-onlyin.log"
    error_log_path var/"log/maillite-onlyin.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/maillite-onlyin version")
  end
end
