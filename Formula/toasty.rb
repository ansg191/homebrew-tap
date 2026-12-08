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

  bottle do
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/toasty-0.12.0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3c0ee2e9a47b76c3ad5b83dec1e9bb073a697f7463ec321e9c8af5026a34210b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8b0d7e9563362d8141733754d7a3f26c3babf75fcc13452a0b90ea891920fb0"
    sha256 cellar: :any,                 arm64_linux:       "57f5bd957cefac4a0e6501ac3170d5c39fedac670b5578766d57c35279fe7e38"
    sha256 cellar: :any,                 x86_64_linux:      "81e8546bc47deaaf54aa04c0551696b58e83805113be0ba604df70cc1582ec74"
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
