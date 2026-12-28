# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.19.0/chepherd_0.19.0_darwin_arm64.tar.gz"
      sha256 "05488a6d080f0c7ce99963e24df5c4e1503b087bfecb55de2e81fdb72456590d"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.19.0/chepherd_0.19.0_darwin_amd64.tar.gz"
      sha256 "4cb9cda9c45859d918bcc8b4a7738966ae9e483155160d3827bf5298819c0096"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.19.0/chepherd_0.19.0_linux_arm64.tar.gz"
      sha256 "b1f6e21804ffb6da55c23bdf73b8b7ea45002b98c1149c320e4636cbd008b93a"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.19.0/chepherd_0.19.0_linux_amd64.tar.gz"
      sha256 "49bc8371d9f9849a468e477d5ab4c3472cb8ff123c7dd061835631f4f0a44ac4"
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
