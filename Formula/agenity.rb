# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.26.0/chepherd_0.26.0_darwin_arm64.tar.gz"
      sha256 "b49ea9f902161bb3856b2c807260e3fb7c7217eeaa3815895a30ecd758c7e0f0"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.26.0/chepherd_0.26.0_darwin_amd64.tar.gz"
      sha256 "0097f698ddbf3092508c6afe25adb65ab6e748d75a1f52a8f901ff0404084d2d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.26.0/chepherd_0.26.0_linux_arm64.tar.gz"
      sha256 "06adf193381e9b1aea4079604a732af3ea01dcf362280444da470752b94cdaec"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.26.0/chepherd_0.26.0_linux_amd64.tar.gz"
      sha256 "7c9592ec2c298413682c7045122c9e8ecddf9961eb60828f27d906c4d2209914"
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
