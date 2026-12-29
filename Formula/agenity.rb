# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.32.0/chepherd_0.32.0_darwin_arm64.tar.gz"
      sha256 "7370b6520b5cd807da6a0fc299c130a59b1e84c02f376d34169380e699884105"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.32.0/chepherd_0.32.0_darwin_amd64.tar.gz"
      sha256 "5826a0f7a75f9a3222d0868e7d75d960501954eeed50b2d98ad9f208d2bbf185"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.32.0/chepherd_0.32.0_linux_arm64.tar.gz"
      sha256 "99c80bfef859bb8425bc3ba988a9ab3d95c792721005b1e670368f7e3bf547f8"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.32.0/chepherd_0.32.0_linux_amd64.tar.gz"
      sha256 "43b0810305666f247dd2d162d890f571a12d7a4aa0b984a652804a1f4188689d"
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
