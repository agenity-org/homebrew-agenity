# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.22.0/chepherd_0.22.0_darwin_arm64.tar.gz"
      sha256 "e9dba89d879d0dc0dc178a6f1efe7dd8b5aa5369ea4e431769816db929561a84"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.22.0/chepherd_0.22.0_darwin_amd64.tar.gz"
      sha256 "a584c3760175cb1e2244cfdd8415a9db201569312d7d30c21a8db5a146ca33b8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.22.0/chepherd_0.22.0_linux_arm64.tar.gz"
      sha256 "32f31d705b96a484c6c0ee15348d4cab776d2e5e54f53614abb2035016739109"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.22.0/chepherd_0.22.0_linux_amd64.tar.gz"
      sha256 "781991c9598aee5748085a9ef9adde4c829867ec8cd980e08edbf4c929e23381"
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
