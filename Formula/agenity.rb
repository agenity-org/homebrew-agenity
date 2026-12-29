# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.30.0/chepherd_0.30.0_darwin_arm64.tar.gz"
      sha256 "6e3d25a454e98a1db312fb0392a274837b36c90e889713a2136e79384acbe4c2"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.30.0/chepherd_0.30.0_darwin_amd64.tar.gz"
      sha256 "eabe8bfe40368cfa586d0c78e0cde51fc697ffbe9b561bccddae488d493e4859"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.30.0/chepherd_0.30.0_linux_arm64.tar.gz"
      sha256 "15781d87fb56ff8434b312cc93b66863c7892d31a2fb9d588cf670f553c24f4e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.30.0/chepherd_0.30.0_linux_amd64.tar.gz"
      sha256 "62e8b525f21f85c1b88eb250ddb1c83462e4c1cddd3303ed3b09fccfc4e37959"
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
