class Bhc < Formula
  desc "Basel Haskell Compiler - native code Haskell compiler"
  homepage "https://arcanist.sh/bhc/"
  version "0.2.29"
  license "BSD-3-Clause"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/arcanist-sh/bhc/releases/download/v0.2.29/bhc-aarch64-darwin.tar.gz"
      sha256 "a8edfa733513a2e0ec7b66659fc8a860120f510325023d5a1492ea015896d5af"
    else
      odie "bhc is not available for Intel Macs. Apple Silicon required."
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/arcanist-sh/bhc/releases/download/v0.2.29/bhc-x86_64-linux.tar.gz"
      sha256 "30c28319a73bb282e83095793d78aa3d6ee33e742b84f4c3eaf078ae89cad5ad"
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
