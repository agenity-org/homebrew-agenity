# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.8/chepherd_0.9.8_darwin_arm64.tar.gz"
      sha256 "dad350714edf7aea1ce894ba5fc07028e1076adeac1374bf0e784d8de07d425e"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.8/chepherd_0.9.8_darwin_amd64.tar.gz"
      sha256 "14aa91652f0eb3539ac57bf24747af224d6a6249f477fd4837f7e4bc2595a2a7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.8/chepherd_0.9.8_linux_arm64.tar.gz"
      sha256 "f0a9205a07d36886dad147e775eca1f4bb072df063798bfc11833fadffc6d662"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.8/chepherd_0.9.8_linux_amd64.tar.gz"
      sha256 "0576867666dc4d8397d5a4e49eb1e4a8b4e50c1e7ede09379a91eb2a97d701ba"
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
