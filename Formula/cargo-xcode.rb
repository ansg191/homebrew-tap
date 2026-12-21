class CargoXcode < Formula
  desc "Make Xcode project files from Cargo projects"
  homepage "https://gitlab.com/kornelski/cargo-xcode"
  url "https://gitlab.com/kornelski/cargo-xcode/-/archive/v1.11.2/cargo-xcode-v1.11.2.tar.gz"
  sha256 "203b553f0ac8ba41f23954ed1770950becd2cc13a165c2fc7b3b370e95f80f16"
  license "MIT"
  head "https://gitlab.com/kornelski/cargo-xcode.git", branch: "main"

  bottle do
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/cargo-xcode-1.11.2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bad7792dec111c0f8db9ba5757c87dfb77964b288f376457862ca62b43168ee7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a185266ab68eb5c66e9b3ee776c5935ac4ccd51263d1ca944e1fc06b0c16e944"
  end

  depends_on "rust" => [:build, :test]
  depends_on :macos

  deny_network_access!

  def fetch
    # Upstream does not commit a `Cargo.lock`
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "demo"
      version = "0.1.0"
      edition = "2021"

      [lib]
      crate-type = ["staticlib"]
    TOML
    (testpath/"src/lib.rs").write ""

    ENV.prepend_path "PATH", formula_opt_bin("rust")
    system bin/"cargo-xcode"
    assert_path_exists testpath/"demo.xcodeproj/project.pbxproj"
  end
end
