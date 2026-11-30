class Printcat < Formula
  desc "Print and preview ESC/POS receipts and labels"
  homepage "https://printcat.io"
  url "https://github.com/duala-digital/homebrew-tap/releases/download/desktop-v0.5.0/printcat-0.5.0-linux-x64.tar.gz"
  version "0.5.0"
  sha256 "9e5dd1629b268b6ed3dcc5c67b09159e00ffccd9fb40c13bdae3fd77b9bb1830"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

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
