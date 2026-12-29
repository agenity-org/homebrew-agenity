# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.23.0/chepherd_0.23.0_darwin_arm64.tar.gz"
      sha256 "8cd0c82bdb9794935109f1ca6ab6c950d39866c39ad5a07fe7b023701eeca9d4"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.23.0/chepherd_0.23.0_darwin_amd64.tar.gz"
      sha256 "14281d6b27c7bb7e20c372bc5dc1ef03a3a80840d1566b0dcd51fb4f35a1329f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.23.0/chepherd_0.23.0_linux_arm64.tar.gz"
      sha256 "10c796d8e4a5d5d88d1482776628452413eab6282d824672b8559aa7c327e10a"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.23.0/chepherd_0.23.0_linux_amd64.tar.gz"
      sha256 "e55a15292470d588bb931f9065abcc300495e68f9c863be92ca381e09a0b76cd"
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
