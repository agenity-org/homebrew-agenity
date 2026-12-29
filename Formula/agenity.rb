# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.24.0/chepherd_0.24.0_darwin_arm64.tar.gz"
      sha256 "4cdd8b1477a3a84984f184a87360608306541cce80a03e8f61ceced67eac7ebf"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.24.0/chepherd_0.24.0_darwin_amd64.tar.gz"
      sha256 "354cdf684dde7d66ba198e6865ff591c90d353be8cb6c53fede257d2173f4846"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.24.0/chepherd_0.24.0_linux_arm64.tar.gz"
      sha256 "819366d675987a0d4cca8f43e78c78d0fda6afb061160b4d8833310684ffa4b6"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.24.0/chepherd_0.24.0_linux_amd64.tar.gz"
      sha256 "c4d8f360d0e98efba724123e648c7d952c645dfbb33fa65f036aacdd1a75923b"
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
