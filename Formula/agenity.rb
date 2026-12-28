# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.1/chepherd_0.18.1_darwin_arm64.tar.gz"
      sha256 "0612f607904730a4bbf381d802e2c9c8927fbb3dad5aad4ed9bbd62c4fc1142c"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.1/chepherd_0.18.1_darwin_amd64.tar.gz"
      sha256 "fd6a2e40c78a899badc42da8c31f4f2c457dbf2f8739299b4f7e385379ef478d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.1/chepherd_0.18.1_linux_arm64.tar.gz"
      sha256 "53d938b91cf76d80f4640737f78f92aec1aaffdf2027368e02ab907839c2b840"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.1/chepherd_0.18.1_linux_amd64.tar.gz"
      sha256 "5622bf652d7387b60ccd3fceeb2ca684a40b5dd38b8e47f9eb907e419474c342"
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
