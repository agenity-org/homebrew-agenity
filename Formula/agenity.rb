# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.10.0/chepherd_0.10.0_darwin_arm64.tar.gz"
      sha256 "1588354371b43373f6dd837bd16fb7e8465330ebd0a552ebe128e100dc5846da"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.10.0/chepherd_0.10.0_darwin_amd64.tar.gz"
      sha256 "d974c37c2f3befe2fb89b1dc73f9562a067b570100ee343555131e3ae77af946"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.10.0/chepherd_0.10.0_linux_arm64.tar.gz"
      sha256 "4b62e4ab41602d363b24bc39886156f24fb4cc2ccfbac6abcb32b8d360fc36bc"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.10.0/chepherd_0.10.0_linux_amd64.tar.gz"
      sha256 "2c554edf8adde0e2fc62dd6d7885c002805d7b4805398ecc1a4c9f43a1b463b0"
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
