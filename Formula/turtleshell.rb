class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.6.0-rc.1"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.6.0-rc.1/turtleshell-0.6.0-rc.1-darwin-amd64.tar.gz"
      sha256 "3cd2cee38f0cf2a888a771cea6fcd3c3bd201cd8d0dd4ccf944fa53a6a9e480d"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.6.0-rc.1/turtleshell-0.6.0-rc.1-darwin-arm64.tar.gz"
      sha256 "807daaa41a40aec4d0caac948c3ce2d1c82258367fd2c5404e99f1ab2145859a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.6.0-rc.1/turtleshell-0.6.0-rc.1-linux-amd64.tar.gz"
      sha256 "1c8730ad8454bfd629766138f7537f6b2fcace64106f7bae0b1f475dd2f57514"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.6.0-rc.1/turtleshell-0.6.0-rc.1-linux-arm64.tar.gz"
      sha256 "931c8d254c07d7460fd64dc60d4abecb23b18c76b6d2e801fb650970611c2314"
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
