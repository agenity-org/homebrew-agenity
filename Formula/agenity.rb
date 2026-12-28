# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.21.0/chepherd_0.21.0_darwin_arm64.tar.gz"
      sha256 "a8823ef0272109b59b0c6a62f6c9130d9f281fcbd864936f793dde4e5225ca33"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.21.0/chepherd_0.21.0_darwin_amd64.tar.gz"
      sha256 "0adffeca2ff6c67ea6052ef68d3babad4d7dee6465da10b72bd19702a71c50e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.21.0/chepherd_0.21.0_linux_arm64.tar.gz"
      sha256 "ed22b8a0ab4b003e299dbe4c28b417bfdba7620863921e34b134575ebb16827b"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.21.0/chepherd_0.21.0_linux_amd64.tar.gz"
      sha256 "a2cf4bc591031c797abd4baeb45c70e9779efa7677233136ba168406b68b11c5"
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
