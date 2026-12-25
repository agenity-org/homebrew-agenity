# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.0/chepherd_0.12.0_darwin_arm64.tar.gz"
      sha256 "d4da268ed75165d2ec0c97368d2f2d6ec086f3fa848e99348c00e923c7574516"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.0/chepherd_0.12.0_darwin_amd64.tar.gz"
      sha256 "bfccd040ce36dd7d84e9e2d327f008d93677836167c2cd667d1fd7d679600f54"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.0/chepherd_0.12.0_linux_arm64.tar.gz"
      sha256 "216a5504e6d518b0324f8a1ea5ebdf90578bd9e5dba7fdf52bac43fc1f89d2ea"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.12.0/chepherd_0.12.0_linux_amd64.tar.gz"
      sha256 "6d79b95c123986e9c1912580debe71f5e788d929bd4f567fd713ba1b25aa2b6f"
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
