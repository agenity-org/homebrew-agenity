# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.1/chepherd_0.13.1_darwin_arm64.tar.gz"
      sha256 "044ff1ca38108086fe166ff8dfa649f0d81d4173f9a01222a922c420bb756ae4"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.1/chepherd_0.13.1_darwin_amd64.tar.gz"
      sha256 "adffb5594f06748adc6e59fac5b55d6b833fa902d316e9f5f040c6d9eccce698"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.1/chepherd_0.13.1_linux_arm64.tar.gz"
      sha256 "007428f80fa03b739004fd99310d5bf01b965a0e8a9ad3544686f7964cbc023f"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.13.1/chepherd_0.13.1_linux_amd64.tar.gz"
      sha256 "9b5536afb4bbded10bf77c2e031fbd7d15a087462d913c45c5ceb7248f276f6b"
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
