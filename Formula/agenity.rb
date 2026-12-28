# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.0/chepherd_0.18.0_darwin_arm64.tar.gz"
      sha256 "92185a8ffd4d6197d4c4446a1fe670ffccb5f45e7ffce8adfa914a4a13a6a784"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.0/chepherd_0.18.0_darwin_amd64.tar.gz"
      sha256 "50665dc39aa988822fe08c4cac24f6ff6af8570d9e591360a345f8d7f76f2fa5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.0/chepherd_0.18.0_linux_arm64.tar.gz"
      sha256 "d509655a48bea3c015a11c112da89065b62965ecd812906973d592255b0e3960"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.18.0/chepherd_0.18.0_linux_amd64.tar.gz"
      sha256 "8efc67dce3a66bc500be9bcf5a3e08c50b3a035d81030e1e47ce8d40403e164f"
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
