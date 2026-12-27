# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.0/chepherd_0.14.0_darwin_arm64.tar.gz"
      sha256 "207ed10e7d26ebb06021606b58357adbd394fc57800c350fa42dea72ab738243"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.0/chepherd_0.14.0_darwin_amd64.tar.gz"
      sha256 "97c8aa2a23a83f8b52d3cd7641d1267d66d2cf436b133a01a30d35d5d5295124"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.0/chepherd_0.14.0_linux_arm64.tar.gz"
      sha256 "765d4811dc4ec9fb277b715e2c9a13ed10e1d1aa4f2b274088d8cde53e019572"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.14.0/chepherd_0.14.0_linux_amd64.tar.gz"
      sha256 "4f83713fbc60659733b530b869c4e750513903bd9c8a0f0e00e80b689785dbe3"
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
