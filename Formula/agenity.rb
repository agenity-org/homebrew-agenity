# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.29.0/chepherd_0.29.0_darwin_arm64.tar.gz"
      sha256 "3d66bcce570772f89b81bb29deca06ceb1c79304661090f3f75e3a4250933cae"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.29.0/chepherd_0.29.0_darwin_amd64.tar.gz"
      sha256 "293d78dd8c444b4586ebd387eff8e156f0b068cc82e116c47bb9eba873426e17"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.29.0/chepherd_0.29.0_linux_arm64.tar.gz"
      sha256 "3298ce158c7d29c2e0c1b67c913cef1e6b713fd3c2fbfd0993d6a650e89a3d42"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.29.0/chepherd_0.29.0_linux_amd64.tar.gz"
      sha256 "d8e8c1bf4a5f4836dee2d8f283158fd8b05e853ab085698cb9b317cf282792e5"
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
