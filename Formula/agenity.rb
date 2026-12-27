# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.16.0/chepherd_0.16.0_darwin_arm64.tar.gz"
      sha256 "0b3237aa27ecae0d49b0c006e37128aa21789f1b64a9fd5d6eedb9fba7bb8c8f"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.16.0/chepherd_0.16.0_darwin_amd64.tar.gz"
      sha256 "af9f379be6bf1f58a5477058269a6ae19c890af53aa357f0fe9a2e6f86334cc7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.16.0/chepherd_0.16.0_linux_arm64.tar.gz"
      sha256 "4abdb115ca7aa3477db79c384b45e853f2d1b66b70a6c68d857cae464d9cad8a"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.16.0/chepherd_0.16.0_linux_amd64.tar.gz"
      sha256 "1a21733ba30d47984cb2a6a63335f82a18cf72b14eaedd330d6e111da08df505"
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
