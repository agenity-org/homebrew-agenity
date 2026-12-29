# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    depends_on macos: :ventura # Go 1.27 needs it

    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.28.0/chepherd_0.28.0_darwin_arm64.tar.gz"
      sha256 "013e6b0accbd455f6a250da3d3f7eec7e7b9ecf35304a6c866f3038bbdd50825"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.28.0/chepherd_0.28.0_darwin_amd64.tar.gz"
      sha256 "ecee2801f1f15c0a26ed8043b44e400024901ec5d128c454b510d1a95e5f93ab"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.28.0/chepherd_0.28.0_linux_arm64.tar.gz"
      sha256 "d0e4a8939d6e0cc9fe6d8565536a1611c5cfd4a5cf1e9a12ba38073c3307314a"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.28.0/chepherd_0.28.0_linux_amd64.tar.gz"
      sha256 "4e9a4da00402d1f57f995003fd8b7341025205590bb10e93e05bf65eed747450"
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
