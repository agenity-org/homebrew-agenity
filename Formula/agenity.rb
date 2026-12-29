# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.25.0/chepherd_0.25.0_darwin_arm64.tar.gz"
      sha256 "12a224f6b8fd85b1521da6c3d42f75e2ae4ac8be19c03811ef28838f72708b3b"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.25.0/chepherd_0.25.0_darwin_amd64.tar.gz"
      sha256 "40ff9b85b9330d37ea8b708838fb8be186daf54a27076f655872f724a0c3bcc2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.25.0/chepherd_0.25.0_linux_arm64.tar.gz"
      sha256 "e3e1ef2869bb81e183cd29645e3f01e2a13e2f6cb5c99e03cd4344ac1309cbaf"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.25.0/chepherd_0.25.0_linux_amd64.tar.gz"
      sha256 "a43a96f686957c2f99b657417c022c6acf830469c3320ce5f5eca76664727d5a"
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
