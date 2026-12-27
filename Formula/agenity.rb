# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.1/chepherd_0.14.1_darwin_arm64.tar.gz"
      sha256 "50a487fddba3ea6cbb9305423550251a21850d2eeb19a5cde59e2b10b03e536b"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.1/chepherd_0.14.1_darwin_amd64.tar.gz"
      sha256 "43af80aa9aaa83468d5d11489b6fcc62445e082b0c062c5551fa141b2119caac"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.1/chepherd_0.14.1_linux_arm64.tar.gz"
      sha256 "d842c1886fa192fec7e574acf2eca2c5074d8903b3453f77bddc14784cf4b1ba"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.1/chepherd_0.14.1_linux_amd64.tar.gz"
      sha256 "5abf782e44893d3875e6be747246b6c23132638a9fcdff85c07d4495b97becbb"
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
