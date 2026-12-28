class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.7.0-rc.1"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.7.0-rc.1/turtleshell-0.7.0-rc.1-darwin-amd64.tar.gz"
      sha256 "91eae265c0438aa032db9cc167abdb5e63924b5c1644a94b1c1501851cf87a57"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.7.0-rc.1/turtleshell-0.7.0-rc.1-darwin-arm64.tar.gz"
      sha256 "238cb4281ef4f6a500076335c6ea34030a02e37b535a254f425fb6f7d41a0f02"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.7.0-rc.1/turtleshell-0.7.0-rc.1-linux-amd64.tar.gz"
      sha256 "fbb2bb547ba73b5151636491c64bfada6f1d34cb144deb5626fb06122e52d5bb"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.7.0-rc.1/turtleshell-0.7.0-rc.1-linux-arm64.tar.gz"
      sha256 "94068c0a1da953c66f54b4aa7fff8dd3168400b2d2ebe82a067a3de238e5ee38"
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
