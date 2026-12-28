class Hx < Formula
  desc "Whole Haskell toolchain in one fast binary"
  homepage "https://arcanist.sh/hx/"
  version "0.12.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/arcanist-sh/hx/releases/download/v0.12.0/hx-v0.12.0-aarch64-apple-darwin.tar.gz"
      sha256 "c104985e6455457a6118bca61c448b16ace65370bb6cadf90bd32ba6c69d31b6"
    else
      url "https://github.com/arcanist-sh/hx/releases/download/v0.12.0/hx-v0.12.0-x86_64-apple-darwin.tar.gz"
      sha256 "7cd35dc91225674ac91b3885bc6e4b12bab46842ca5d2bb2b4a5a05f944fd897"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/arcanist-sh/hx/releases/download/v0.12.0/hx-v0.12.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "aa5252b22e32436d147ba662f9e589c9ea99d75664df3df4a9ea97626be82ad8"
    else
      url "https://github.com/arcanist-sh/hx/releases/download/v0.12.0/hx-v0.12.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "88ed5aa142ed45515263432d13ab6bb725af294ce74eb5f6ed085fea4ad1b595"
    end
  end

  def install
    # Installed as `hxs`, not `hx`: the Helix editor already provides an `hx`
    # binary and ships in homebrew-core, so `bin.install "hx"` fails at the
    # link step for anyone who has it. Homebrew formulae have no install-time
    # choice, so unlike install.sh we cannot detect and adapt -- we have to
    # pick one name for everyone.
    #
    # Rename rather than `conflicts_with "helix"`. Helix's own conflicts
    # (evil-helix, hex) are all editors, genuine alternatives to it; a Haskell
    # toolchain is not, and someone may reasonably want both. This follows the
    # same convention as fcrackzip renaming zipinfo to fcrackzipinfo.
    bin.install "hx" => "hxs"

    # Generate completions from the installed binary rather than shipping the
    # archive's copies: those are generated under the default name and would
    # register against `hx`, a command this install does not provide.
    (bash_completion/"hxs").write Utils.safe_popen_read("#{bin}/hxs", "completions", "generate", "bash")
    (fish_completion/"hxs.fish").write Utils.safe_popen_read("#{bin}/hxs", "completions", "generate", "fish")
    (zsh_completion/"_hxs").write Utils.safe_popen_read("#{bin}/hxs", "completions", "generate", "zsh")
  end

  def caveats
    <<~EOS
      Installed as `hxs` rather than `hx`, because the Helix editor already
      provides an `hx` binary. Every command works the same, spelled `hxs`.

      If you do not use Helix and want the shorter name:
        ln -s #{bin}/hxs $HOMEBREW_PREFIX/bin/hx
    EOS
  end

  test do
    # The version banner is named from argv[0] as of #19, so a binary
    # installed as hxs reports "hxs <version>", not "hx <version>".
    assert_match "hxs #{version}", shell_output("#{bin}/hxs --version")
  end
end

