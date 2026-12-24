# typed: false
# frozen_string_literal: true

class Agenity < Formula
  desc "Runtime and dashboard for teams of AI coding agents"
  homepage "https://github.com/agenity-org/agenity"
  version "0.9.7"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.7/chepherd_0.9.7_darwin_arm64.tar.gz"
      sha256 "a1b6648fc84752f23f0401607e9a2c2480e153cc045d4242e94bb77fa699f43d"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.7/chepherd_0.9.7_darwin_amd64.tar.gz"
      sha256 "02bfcdb56853b6c3cea11ba422722db685ae5df58b37be940fba78470342006a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.7/chepherd_0.9.7_linux_arm64.tar.gz"
      sha256 "abca77d4523d5319598dfa0b0934b5173e55c8cfe8a476d71edf999691fb6ac9"
    end
    on_intel do
      url "https://github.com/agenity-org/agenity/releases/download/v0.9.7/chepherd_0.9.7_linux_amd64.tar.gz"
      sha256 "ea7ddc772a71b36052977d2c56134e2bf2484bef4f2304895337c47b0f7eb7d5"
    end
  end

  def install
    # The archive holds the program under its old name; both names work.
    bin.install "chepherd"
    bin.install_symlink "chepherd" => "agenity"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agenity version")
  end
end
