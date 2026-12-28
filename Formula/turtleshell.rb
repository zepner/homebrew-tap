class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.8.0-rc.1"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.8.0-rc.1/turtleshell-0.8.0-rc.1-darwin-amd64.tar.gz"
      sha256 "a4a51e5c388828565642496c38db9fc0f59e41a906e7a7fdfdcae98cbf4df6e1"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.8.0-rc.1/turtleshell-0.8.0-rc.1-darwin-arm64.tar.gz"
      sha256 "d86b94ad311422ee0ed14e71efb03efb8322d1dee94ce5e220494c05205abaf2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.8.0-rc.1/turtleshell-0.8.0-rc.1-linux-amd64.tar.gz"
      sha256 "662d47be479e228b08481384fb5f30f80a4831b9f63d174462d184a632aa2c46"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.8.0-rc.1/turtleshell-0.8.0-rc.1-linux-arm64.tar.gz"
      sha256 "86703e724fffa417913a8262dd6effd244cd2c30d1fb10f0f4cfe34b457ead66"
    end
  end

  def install
    bin.install "turtle"
  end

  def caveats
    <<~EOS
      Start Docker Desktop or Docker Engine, then run:

        turtle start myapp

      Developer preview: trusted local development only.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/turtle version").strip
    system bin/"turtle", "new", "smoke-test"
    assert_path_exists testpath/"smoke-test/AGENTS.md"
    system bin/"turtle", "build", "smoke-test", "smoke-test.turtle"
  end
end
