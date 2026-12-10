class Kanidm < Formula
  desc "Client tools for the Kanidm identity management platform"
  homepage "https://kanidm.com/"
  url "https://github.com/kanidm/kanidm/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "0f52dd527e24f3b694b44d0c3bb99fd41e6362348ce0c6d04cd373e669e2c263"
  license "MPL-2.0"
  head "https://github.com/kanidm/kanidm.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/kanidm-1.12.3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdbd9eca139578451e3c5ecdecbf0c1160a903f7066b3887ac396cdf6f73865e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed2e9909693c45163c36cb4ca0d2cf52251a1eb323483f454047ebf73ca733d8"
    sha256 cellar: :any,                 arm64_linux:       "fac71a0e3f53012a4355850a14b95fc59a27eded688a9466f91c35f3d75af082"
    sha256 cellar: :any,                 x86_64_linux:      "e0b0b5267a377bdc9356aec1b9476d4d12c4573d2b6cb18d58f4b14bddf56eba"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "systemd"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream forces the `clang` and `lld` linker on Linux
    rm ".cargo/config.toml" if OS.linux?

    # The build profile sets the system-wide client config path
    cp "libs/profiles/release_freebsd.toml", "libs/profiles/homebrew.toml"
    inreplace "libs/profiles/homebrew.toml", "/usr/local", HOMEBREW_PREFIX
    ENV["KANIDM_BUILD_PROFILE"] = "homebrew"

    system "cargo", "install", *std_cargo_args(path: "tools/cli")

    %w[kanidm kanidm_ssh_authorizedkeys_direct].each do |cmd|
      completions = "target/release/build/kanidm_tools/completions"
      bash_completion.install "#{completions}/#{cmd}.bash" => cmd
      fish_completion.install "#{completions}/#{cmd}.fish"
      zsh_completion.install "#{completions}/_#{cmd}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kanidm version")
    assert_match "session", shell_output("#{bin}/kanidm --help")
  end
end
