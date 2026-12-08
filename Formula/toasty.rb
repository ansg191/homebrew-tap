class Toasty < Formula
  desc "Schema management and migration CLI for the Toasty async Rust ORM"
  homepage "https://github.com/tokio-rs/toasty"
  url "https://github.com/tokio-rs/toasty/archive/refs/tags/toasty-cli-v0.12.0.tar.gz"
  sha256 "5eb195d642e4d31fb87607e993d957c4d370fe59abaaebd047735946293cb7d5"
  license "MIT"
  head "https://github.com/tokio-rs/toasty.git", branch: "main"

  livecheck do
    url :stable
    regex(/^toasty-cli-v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/toasty-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/toasty --version")
    assert_match "migrate", shell_output("#{bin}/toasty --help")
  end
end
