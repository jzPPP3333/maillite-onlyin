class MailliteOnlyin < Formula
  desc "Read-only multi-mailbox IMAP inbox & local OTP hub (Zero non-IMAP outbound code)"
  homepage "https://github.com/jzPPP3333/maillite-onlyin"
  version "1.3.13"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.13/maillite-onlyin-v1.3.13-darwin-arm64.tar.gz"
      sha256 "11a9ad28f2658b896438162f727876c239c0756416094227d81b9682f2ca892a"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.13/maillite-onlyin-v1.3.13-darwin-amd64.tar.gz"
      sha256 "7fec62a03bbb41d131b929cb71d0cbe50266189fc8915ad3ed011bfb448f1b98"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.13/maillite-onlyin-v1.3.13-linux-arm64.tar.gz"
      sha256 "0339d384d7c591cc5e4ca9ba40772e3b0b926d6d85465f7b5c85e484eadbfac1"
    else
      url "https://github.com/jzPPP3333/maillite-onlyin/releases/download/v1.3.13/maillite-onlyin-v1.3.13-linux-amd64.tar.gz"
      sha256 "e2bb0cb830eff6d45327a55c3cb8da25725e67127e19a3cfa09dfb673a34db8a"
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
