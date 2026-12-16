class Kubemask < Formula
  desc "Create fictional Kubernetes examples that preserve Service selector mismatches"
  homepage "https://github.com/wonderg/kubemask"
  version "0.2.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "da2d3b282e633a87fc1c1c1d7e6166fa3f2e13eb888d8a611c265871b08ca1aa"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "cbb754e13b52e8f517580a4e64fa9bc392f7546c176ebd068e41fdcd62cd6352"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "1fe894988bfcef90facdd802cc7284f78647019e7329e01552577c6f28279921"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "482187aa2ba7b90d5fb704e67e39064cc38a25026af45fdde6c12ba955482a78"
    end
  end

  def install
    bin.install "kubemask"
    pkgshare.install "examples"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubemask --version")
    sample = pkgshare/"examples/input.yaml"
    assert_match "tier=worker", shell_output("#{bin}/kubemask ask #{sample}")
    assert_match "Nothing sent", shell_output("#{bin}/kubemask ask #{sample} --provider codex")
    assert_match "Nothing sent", shell_output("#{bin}/kubemask ask #{sample} --provider claude")

    system bin/"kubemask", "reproduce", sample, "--out", "pair"
    mismatch = (testpath/"pair/mismatch.yaml").read
    control = (testpath/"pair/control.yaml").read
    refute_match "basket-worker", mismatch
    refute_equal mismatch, control
  end
end
