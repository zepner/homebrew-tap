class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.9.0-rc.1"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.1/turtleshell-0.9.0-rc.1-darwin-amd64.tar.gz"
      sha256 "3ecb48c19555fb8a8935daa119adc4abe47c17d7993ab85fc8a4b53c82ba954e"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.1/turtleshell-0.9.0-rc.1-darwin-arm64.tar.gz"
      sha256 "1e1ad7c5e5e42017b3848b77a88c71e8b6c93f78e5d389639e863370237df654"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.1/turtleshell-0.9.0-rc.1-linux-amd64.tar.gz"
      sha256 "ee21690ed3120290a14cdeb938e7d169126f2af36206bd8267035b31b0ae630c"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.1/turtleshell-0.9.0-rc.1-linux-arm64.tar.gz"
      sha256 "311232e5e7f81bdecaab29aaf235cb021eea5116ecf5e634d05b12306da00451"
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
