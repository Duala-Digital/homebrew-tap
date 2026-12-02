class Printcat < Formula
  desc "Print and preview ESC/POS receipts and labels"
  homepage "https://printcat.io"
  version "0.5.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/duala-digital/homebrew-tap/releases/download/desktop-v0.5.0/printcat-0.5.0-macos-arm64.tar.gz"
      sha256 "46bc5d9d78d5938ed930e0059402a067c625e2deadbf1fe68b51c8f1c67a5aaa"
    end

    on_intel do
      url "https://github.com/duala-digital/homebrew-tap/releases/download/desktop-v0.5.0/printcat-0.5.0-macos-x64.tar.gz"
      sha256 "d829929b15c973c0932374577278c50711d546347b3fc44f1ce425fd0e1d7fd4"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/duala-digital/homebrew-tap/releases/download/desktop-v0.5.0/printcat-0.5.0-linux-x64.tar.gz"
      sha256 "3f27add0d59e20caae272e6fbaf47b1ccbca05c34323a36c39a15b9e978228dc"
    end
  end

  def install
    bin.install "printcat"
  end

  test do
    assert_equal "printcat #{version}", shell_output("#{bin}/printcat --version").strip

    # The profile catalog is compiled into the binary, so listing it proves the
    # embedded pack survived packaging.
    catalog = shell_output("#{bin}/printcat profiles list --json --non-interactive")
    assert_match "REFERENCE", catalog

    # Render a short ESC/POS stream to PNG: initialise, emphasise a line, cut.
    (testpath/"job.hex").write <<~HEX
      1b 40
      1b 45 01 45 53 43 50 4f 53 1b 45 00 0a
      1d 56 00
    HEX

    system bin/"printcat", "render", testpath/"job.hex",
           "--profile", "REFERENCE",
           "--output", testpath/"job.png",
           "--non-interactive"

    assert_path_exists testpath/"job.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"job.png").binread(8)
  end
end
