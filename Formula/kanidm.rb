class Kanidm < Formula
  desc "Client tools for the Kanidm identity management platform"
  homepage "https://kanidm.com/"
  url "https://github.com/kanidm/kanidm/archive/refs/tags/v1.12.4.tar.gz"
  sha256 "475b4f4094669bd09cc8407d992ba2e72c7433b7355ea2a4abcc1b1a3063b232"
  license "MPL-2.0"
  head "https://github.com/kanidm/kanidm.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/kanidm-1.12.4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9737c10b506b7e92322541a25f6aa2958de70c6868ed3fa8875ed7a3223bee1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a6500f82a40396d657bb10fad50e0103503a3b1b56c8e9e154be0d117416e77"
    sha256 cellar: :any,                 arm64_linux:       "6d4ae00cc4d604efdc34bb407247d8e81776b472c6b213bfacf0f75c09d41609"
    sha256 cellar: :any,                 x86_64_linux:      "7af9cc993c13fa2a36b85e16af37155cf23fe31e60798a3467921f9be8cd3394"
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
