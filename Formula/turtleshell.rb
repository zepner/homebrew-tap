class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.5.1-dev"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.5.1-dev/turtleshell-0.5.1-dev-darwin-amd64.tar.gz"
      sha256 "4ccbc86b3733517d3f190c134a47049486342ab2ab26a50560ec2b426442b308"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.5.1-dev/turtleshell-0.5.1-dev-darwin-arm64.tar.gz"
      sha256 "1016c77a092f7bd9d46a61fb134d1ecc8758ac8fc346b00749ec7c6391c6a000"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.5.1-dev/turtleshell-0.5.1-dev-linux-amd64.tar.gz"
      sha256 "b5662368e19964f3a417bde74942f88e76a8ee6b791091f0addf668eacda8cd2"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.5.1-dev/turtleshell-0.5.1-dev-linux-arm64.tar.gz"
      sha256 "ae9f16ce61378591ac6ae9e0381b59d6c5b4b3f1937156b7ca3f012bb799614b"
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
