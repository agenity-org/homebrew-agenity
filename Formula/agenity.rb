# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.15.0/chepherd_0.15.0_darwin_arm64.tar.gz"
      sha256 "2dec6de4c215efd102762648e980b6aabb6aab62f34064ec6e7fb4d13559141e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.15.0/chepherd_0.15.0_darwin_amd64.tar.gz"
      sha256 "fc0af212cf570b59461a9b7b0504b9abaf5b93702ce48e5238a6e45a1790a052"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.15.0/chepherd_0.15.0_linux_arm64.tar.gz"
      sha256 "5f0fd8908ad06b63f9ecfdc662a5a1b786abf543aaff28b2c59b58c6e2f2c93e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.15.0/chepherd_0.15.0_linux_amd64.tar.gz"
      sha256 "921dbd210a42cffc74d60e126c56f02c31cf5fcff30b2467c5945cf9ccaa3409"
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
