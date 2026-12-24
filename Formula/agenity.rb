# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.9/chepherd_0.9.9_darwin_arm64.tar.gz"
      sha256 "37703af1f6e5f109546f4bbec96ca88d57575ad5427a18f22b494d3b9d87897e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.9/chepherd_0.9.9_darwin_amd64.tar.gz"
      sha256 "4822d55ac00712c4f6ed3145d99a8c95e6951f8a9d8d2190d25ff4bd658938f3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.9/chepherd_0.9.9_linux_arm64.tar.gz"
      sha256 "f6bf391c8fa99ab255abe368a1d584ab671c65b3153ed7be9dcdc6824093ca8e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.9/chepherd_0.9.9_linux_amd64.tar.gz"
      sha256 "bb59715c61f76949a0885e4b4493af916b2470c520a2c0b34cbaaf58ebb45495"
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
