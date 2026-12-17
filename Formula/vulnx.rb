class Vulnx < Formula
  desc "Modern CLI for exploring vulnerability data"
  homepage "https://github.com/projectdiscovery/vulnx"
  url "https://github.com/projectdiscovery/vulnx/archive/refs/tags/v2.1.2.tar.gz"
  sha256 "213cf99cb275acf8fd79681eada2dcfbb50be2b2c9f87f81a37a4db2cf391119"
  license "MIT"
  head "https://github.com/projectdiscovery/vulnx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/ansg191/homebrew-tap/releases/download/vulnx-2.1.2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "77973cac8be7071c738ed270645a31f6cc346815158c163cfe97a5f01be3e585"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a7c7b09016f4fbd1a28e29766289371e803c61cbef1047494b721a8126ed390"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9500ad46382e9910867714592edee17b06c152ab4db96156647f264a516f74a1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "40d537c9656cb6b9cd1e1235c4e5ecdb199129bbe87a23c92278344e0c56fd72"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/projectdiscovery/vulnx/v2/cmd/vulnx/clis.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/vulnx"

    generate_completions_from_executable(bin/"vulnx", "completion", "--disable-update-check")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vulnx version 2>&1")
  end
end
