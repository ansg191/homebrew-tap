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
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/kanidm-1.12.2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa5496e6c07c121bd22d8ef96d9782f20981cd79a2ec7e0def8ef01823d2e861"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc7221b211c6a1977ce8bd00a26576fa56c331b0fccd8fa98a6636b4fe49a875"
    sha256 cellar: :any,                 arm64_linux:       "a8ccade72876646cfe482d9def01126e466747ca79e9fc46ae3065cab1dc1f8c"
    sha256 cellar: :any,                 x86_64_linux:      "d5f6b996e41a9b3381f15fcdb9c6075e8856d0140685d5231240b28184fd0dc5"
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
