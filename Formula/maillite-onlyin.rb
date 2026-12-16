class MailliteOnlyin < Formula
  desc "Read-only multi-mailbox IMAP inbox & local OTP hub (Zero non-IMAP outbound code)"
  homepage "https://github.com/jzPPP3333/maillite-onlyin"
  version "1.3.15"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.15/maillite-onlyin-v1.3.15-darwin-arm64.tar.gz"
      sha256 "5de82e3c1fdc0e1128b20a29deb781006672ba5b9d8909011ce6d2aa478ffe76"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.15/maillite-onlyin-v1.3.15-darwin-amd64.tar.gz"
      sha256 "6051a4ae1fc75f49f7afed89729d635e72e9cdedd87a6ccb3b0e62cea4d00471"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.15/maillite-onlyin-v1.3.15-linux-arm64.tar.gz"
      sha256 "a2e413957c5e4fdc2b09e03e297924a870af607cf14dd628fab754d993ccf958"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.15/maillite-onlyin-v1.3.15-linux-amd64.tar.gz"
      sha256 "9568750bf401a7b85c3a4f5901dbcef7492f937894f08e95db6590263caccd93"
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
