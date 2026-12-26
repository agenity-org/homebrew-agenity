# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.0/chepherd_0.13.0_darwin_arm64.tar.gz"
      sha256 "8ccd2613a3e276e8f53e20b9beb04f177be5b61eb32664f5179e51b57045e516"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.0/chepherd_0.13.0_darwin_amd64.tar.gz"
      sha256 "8529d35be377cf445de5045c4ec5cc71e228f00dfc173c8b7500cc4926235e3a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.0/chepherd_0.13.0_linux_arm64.tar.gz"
      sha256 "f101adc43c12c58ca464642e22e94d69505a7c87c90b064c5d0a6012cee91591"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.0/chepherd_0.13.0_linux_amd64.tar.gz"
      sha256 "0cdd95702d8830656e01e2f8679e3171a7b8bcb422f902a95ec4e1a6c034dcc8"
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
