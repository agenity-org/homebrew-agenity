# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.27.0/chepherd_0.27.0_darwin_arm64.tar.gz"
      sha256 "0091baff9a8ff588941597e116580b8aad78d0ff8a60e1e3ae48070700f902a3"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.27.0/chepherd_0.27.0_darwin_amd64.tar.gz"
      sha256 "649b44090dd65b4cd8c3e7e7a3bf2d0adb1aaccf67290831a542bfbb13cb3f14"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.27.0/chepherd_0.27.0_linux_arm64.tar.gz"
      sha256 "82fe815ec9dbfbc6bd7e05ff03507f19da58643a4b39b624d54980b379e1a0c2"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.27.0/chepherd_0.27.0_linux_amd64.tar.gz"
      sha256 "02c04eb172e664c62d33cbb057c04d7027ec0c460a86e78b3ae105e704b18465"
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
