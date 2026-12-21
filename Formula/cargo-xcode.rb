class CargoXcode < Formula
  desc "Make Xcode project files from Cargo projects"
  homepage "https://gitlab.com/kornelski/cargo-xcode"
  url "https://gitlab.com/kornelski/cargo-xcode/-/archive/v1.11.2/cargo-xcode-v1.11.2.tar.gz"
  sha256 "203b553f0ac8ba41f23954ed1770950becd2cc13a165c2fc7b3b370e95f80f16"
  license "MIT"
  head "https://gitlab.com/kornelski/cargo-xcode.git", branch: "main"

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
