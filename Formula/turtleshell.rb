class Turtleshell < Formula
  desc "Build anything. Carry less."
  homepage "https://github.com/zepner/homebrew-tap"
  version "0.9.0-rc.2"

  on_macos do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.2/turtleshell-0.9.0-rc.2-darwin-amd64.tar.gz"
      sha256 "6f6511c6cf3e20aac08e4fec61c18d5b6baf409d35127406744bf7804c736b5c"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.2/turtleshell-0.9.0-rc.2-darwin-arm64.tar.gz"
      sha256 "d975891ee61be4aa4b4420b255f615d6e7aa15b45968ab937821206b4830794a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.2/turtleshell-0.9.0-rc.2-linux-amd64.tar.gz"
      sha256 "d1e075118f4ee74484c6b0dce4c0b9c1c09396d88c4e29edceaa1aae045565a1"
    end
    on_arm do
      url "https://github.com/zepner/homebrew-tap/releases/download/v0.9.0-rc.2/turtleshell-0.9.0-rc.2-linux-arm64.tar.gz"
      sha256 "830c72042f42d65eef40794554cb187fa35278fd570a3f3ebbfc35185999c9d0"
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
    assert_path_exists testpath/"smoke-test/TURTLE.md"
    refute_path_exists testpath/"smoke-test/entity.task.yaml"
    (testpath/"smoke-test/entity.task.yaml").write("title: string!\ncompleted: boolean = false\n")
    system bin/"turtle", "build", "smoke-test", "smoke-test.turtle"
  end
end
