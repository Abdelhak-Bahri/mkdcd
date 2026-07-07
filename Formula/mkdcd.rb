# Homebrew formula for mkdcd.
#
# For a tap, publish this at Abdelhak-Bahri/homebrew-tap and:
#   brew install Abdelhak-Bahri/tap/mkdcd
# Locally:
#   brew install --formula ./Formula/mkdcd.rb
#
# Update `url` and `sha256` to point at a released tarball
# (sha256: shasum -a 256 vX.Y.Z.tar.gz).
class Mkdcd < Formula
  desc "Tiny mkdir + cd shortcut: make a directory (recursively) and cd into it"
  homepage "https://github.com/Abdelhak-Bahri/mkdcd"
  url "https://github.com/Abdelhak-Bahri/mkdcd/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "2c3afbcf7138acee0eaa55a92c8ad7d4c012844e5dcbaebc3f14a6fd8f373112"
  license "MIT"
  head "https://github.com/Abdelhak-Bahri/mkdcd.git", branch: "main"

  def install
    bin.install "bin/mkdcd"
    pkgshare.install "mkdcd.sh", "mkdcd.fish"
  end

  def caveats
    <<~EOS
      A binary can't change your shell's directory, so enable the cd part by
      adding shell integration:

        bash:  eval "$(mkdcd init bash)"   # ~/.bashrc
        zsh:   eval "$(mkdcd init zsh)"    # ~/.zshrc
        fish:  mkdcd init fish | source    # ~/.config/fish/config.fish
    EOS
  end

  test do
    dir = testpath/"a/b/c"
    output = shell_output("#{bin}/mkdcd -q #{dir}").strip
    assert_predicate dir, :directory?
    assert_equal dir.to_s, output
  end
end
