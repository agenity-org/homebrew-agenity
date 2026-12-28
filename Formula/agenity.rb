# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.20.0/chepherd_0.20.0_darwin_arm64.tar.gz"
      sha256 "179c3bf483931c64b23a226d656c59e269e5e3d738ec46522aeb157ffd0b51e9"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.20.0/chepherd_0.20.0_darwin_amd64.tar.gz"
      sha256 "d46f7eacad590db2f49b669b90d1a3d9caca382d6d78ab1e2a2539cd381ca069"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.20.0/chepherd_0.20.0_linux_arm64.tar.gz"
      sha256 "feb86fc3ffec2ff243ad052cd6b836ab49f07fe9f217105a071f9d165c03e03c"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.20.0/chepherd_0.20.0_linux_amd64.tar.gz"
      sha256 "cce6421e86e3a6e659de3518fdcc475005043e2ecfa11c30e22d0802f5dcf580"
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
