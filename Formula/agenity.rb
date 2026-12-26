# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.3/chepherd_0.12.3_darwin_arm64.tar.gz"
      sha256 "96fe1b55c1563b9f211843a992167b2339ea48d41ef03234fc0fb8dbe6327fbe"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.3/chepherd_0.12.3_darwin_amd64.tar.gz"
      sha256 "768abcc2e5284ad6dbfc16631130bf88341d3b31361a807b979290ac5c033c2d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.3/chepherd_0.12.3_linux_arm64.tar.gz"
      sha256 "67768ae915876cc03c5e7470cdbefbe60767e9c24a57a6ca8db4f0570bde90a5"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.3/chepherd_0.12.3_linux_amd64.tar.gz"
      sha256 "53d1d91fae3eaad025c8eb9c405a43a74c43f6ae042c41607793b0c16cb3fbfc"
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
