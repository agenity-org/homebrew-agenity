# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.31.0/chepherd_0.31.0_darwin_arm64.tar.gz"
      sha256 "fc02558e41a0d84157ebddde8f0c2b687db5e7e7413d9fc81e6d0888a128f734"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.31.0/chepherd_0.31.0_darwin_amd64.tar.gz"
      sha256 "e5c40530d5788fc1c3e4d8011f78a4fdeddf880126b398d230ca1ccd80a8c4a5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.31.0/chepherd_0.31.0_linux_arm64.tar.gz"
      sha256 "bc9c858d1daa1de72a863976df8cb368db65fc621935e8bd337a49bbfcb781f2"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.31.0/chepherd_0.31.0_linux_amd64.tar.gz"
      sha256 "8038e69690732d68bc2e0f42c812deede51c4648f388bbf09657871b5ccad08b"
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
