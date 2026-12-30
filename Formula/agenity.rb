# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.33.0/chepherd_0.33.0_darwin_arm64.tar.gz"
      sha256 "edda4fd9bd87e8f022b4bbff7c02c0decba458bafc56e15cd5174fccd81f1583"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.33.0/chepherd_0.33.0_darwin_amd64.tar.gz"
      sha256 "28d71564a281ff9dbd27c413a34355177634d68a34fd6b4376caeda2887ddc9e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.33.0/chepherd_0.33.0_linux_arm64.tar.gz"
      sha256 "8d209802ad776b61150331e16081214d0a12cb5acf3f1fa99e018bab413cc596"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.33.0/chepherd_0.33.0_linux_amd64.tar.gz"
      sha256 "9ec90742415ebefa32e77a7ddb2e923fcd0c290c7b6ec273aa15ea0ae8810b0a"
    end
  end

  def install
    # The archive holds the program under its old name; both names work.
    bin.install "chepherd"
    bin.install_symlink "chepherd" => "agenity"
    prefix.install "THIRD_PARTY_NOTICES"
  end

  test do
    says = shell_output("#{bin}/agenity version")
    assert_match version.to_s, says
    assert_match "in this program", says[/dashboard:.*/]

    # The daemon starts, shows its dashboard, and ends at Ctrl-C with code 0.
    web = free_port
    pid = spawn({ "HOME" => testpath.to_s }, bin/"agenity", "run", "--no-shepherd",
                "--listen", "127.0.0.1:#{web}", "--mcp-listen", "127.0.0.1:#{free_port}")
    page = shell_output("curl --silent --fail --retry 20 --retry-delay 1 --retry-connrefused http://127.0.0.1:#{web}/app/")
    assert_match "<html", page
    Process.kill("INT", pid)
    _, ended = Process.wait2(pid)
    assert_equal 0, ended.exitstatus
  end
end
