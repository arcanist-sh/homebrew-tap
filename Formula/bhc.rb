class Bhc < Formula
  desc "Basel Haskell Compiler - native code Haskell compiler"
  homepage "https://arcanist.sh/bhc/"
  version "0.2.36"
  license "BSD-3-Clause"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/arcanist-sh/bhc/releases/download/v0.2.36/bhc-aarch64-darwin.tar.gz"
      sha256 "5201fb7b0f809cee0c32e0f884af3b333d74ea6fc142684e61b75dbe90d32fd2"
    else
      odie "bhc is not available for Intel Macs. Apple Silicon required."
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/arcanist-sh/bhc/releases/download/v0.2.36/bhc-x86_64-linux.tar.gz"
      sha256 "249edb391c14e0f614d1b40da7a89f2f80a7437bf6cfe1ee28936f39a4c72f19"
    else
      odie "bhc is not available for Linux ARM. x86_64 required."
    end
  end

  def install
    bin.install "bhc"
    # The REPL (`bhc repl` runs the bhci next to bhc) and the IR inspector,
    # in releases that ship them.
    %w[bhci bhi].each { |tool| bin.install tool if File.exist?(tool) }
    # The driver links the RTS and the stdlib archives, not only the RTS.
    lib.install Dir["lib/*.a"]
    pkgshare.install "examples" if File.directory?("examples")
  end

  def caveats
    <<~EOS
      To compile Haskell programs, bhc needs to find its runtime libraries.
      Add to your shell profile:

        export LIBRARY_PATH="#{opt_lib}:$LIBRARY_PATH"

      Example usage:

        echo 'main = putStrLn "Hello!"' > hello.hs
        bhc hello.hs -o hello
        ./hello
    EOS
  end

  test do
    assert_match "bhc", shell_output("#{bin}/bhc --version")
    (testpath/"hello.hs").write 'main = putStrLn "Hello!"'
    ENV["LIBRARY_PATH"] = lib.to_s
    system bin/"bhc", "hello.hs", "-o", "hello"
    assert_equal "Hello!\n", shell_output("./hello")
  end
end
