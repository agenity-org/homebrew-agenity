# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.17.0/chepherd_0.17.0_darwin_arm64.tar.gz"
      sha256 "1a0e4ea2836b319f7c9dbc66a2b50e602d32176bce7b11135582679bdd970be9"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.17.0/chepherd_0.17.0_darwin_amd64.tar.gz"
      sha256 "c6cd593e1dcb05ce77acd7be1b547a0d98d0d3cc2a1f63d640d4ba7e8d8bea9a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.17.0/chepherd_0.17.0_linux_arm64.tar.gz"
      sha256 "f2cb657d0d8b4563188ce81188fb84cdb7f3a24d8bf9d87660acdc9091b7fe13"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.17.0/chepherd_0.17.0_linux_amd64.tar.gz"
      sha256 "36eed21865c3e6e4bf56c626c8dae4320e2391bc877099a7dc4308984ab689a8"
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
