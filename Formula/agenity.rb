# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.11.0/chepherd_0.11.0_darwin_arm64.tar.gz"
      sha256 "c8bae33ffd131a775f6605550b6fe660690e67a17b5c67cd1a770ff3362e878c"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.11.0/chepherd_0.11.0_darwin_amd64.tar.gz"
      sha256 "edf43ed28564d90f73f87a787614992a81e54b70c47148df572c81d06ea2cb82"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.11.0/chepherd_0.11.0_linux_arm64.tar.gz"
      sha256 "27596e11ec1b1b11136a26e14bad3c96247b69d52d9439157a02a4396c2476fd"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.11.0/chepherd_0.11.0_linux_amd64.tar.gz"
      sha256 "0b5aa378a71c538eda20a33f11e05c596a6e4ff74923d509008da34f42dc4d51"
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
