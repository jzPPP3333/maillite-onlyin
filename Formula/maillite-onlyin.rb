class MailliteOnlyin < Formula
  desc "Read-only multi-mailbox IMAP inbox & local OTP hub (Zero non-IMAP outbound code)"
  homepage "https://github.com/jzPPP3333/maillite-onlyin"
  version "1.3.14"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.14/maillite-onlyin-v1.3.14-darwin-arm64.tar.gz"
      sha256 "82c182e0a78e4bc2f618097ed97f8c71576cbfc059e1839217574283f9a0e521"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.14/maillite-onlyin-v1.3.14-darwin-amd64.tar.gz"
      sha256 "7bb580a099dab5eaa0583d411f3437211b50a355275fc39e4ee53e06e40ff5d8"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.14/maillite-onlyin-v1.3.14-linux-arm64.tar.gz"
      sha256 "b2bf5f7ba315781c890fec5d6e0d520631951e1186fb47655cbb56bd4bd73035"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.14/maillite-onlyin-v1.3.14-linux-amd64.tar.gz"
      sha256 "50f49e43c8d76d9149607286ce8757895bba40b01ff57bd9d25dc33fc3da746e"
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
