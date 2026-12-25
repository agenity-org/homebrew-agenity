# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.2/chepherd_0.12.2_darwin_arm64.tar.gz"
      sha256 "3baabf26a1bb75d847c15a30c30ae7e0b159a774f0c535c9d194ad82b5385a9e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.2/chepherd_0.12.2_darwin_amd64.tar.gz"
      sha256 "fa36b83b388afd6072704e1e18f57e926f626f81506879f142067846ed114b16"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.2/chepherd_0.12.2_linux_arm64.tar.gz"
      sha256 "edf8159ed0f5ecae3a32aeda82a8f831665e04c57c9514b7ff2d96f64a06a775"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.2/chepherd_0.12.2_linux_amd64.tar.gz"
      sha256 "ee73b9da7ffd29d404489c4300d968ecc680e8e96520dc6bbcfbe0f9c897eb64"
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
