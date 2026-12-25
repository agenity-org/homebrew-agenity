# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.1/chepherd_0.12.1_darwin_arm64.tar.gz"
      sha256 "71c11573677b2778d2e403e5cb24a6c45546406a1c063ceed7f1648f0ce701f8"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.1/chepherd_0.12.1_darwin_amd64.tar.gz"
      sha256 "f012fe67de688474c676f74cbee09d6a4ace1df09cd5225ea3fdcd9d26479a37"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.1/chepherd_0.12.1_linux_arm64.tar.gz"
      sha256 "3b6440341d68864d50b37c3a915373d706895a7f4cd657c73295460329f3cf02"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.1/chepherd_0.12.1_linux_amd64.tar.gz"
      sha256 "1fd1c34c0408686011462ac67d5710059197bdae6ca0a90e29893246608d9733"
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
