class Kubemask < Formula
  desc "Create fictional Kubernetes examples that preserve Service selector mismatches"
  homepage "https://github.com/wonderg/kubemask"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "c2a4d764b5d2a548dde2b45c1f334221d4e41d51f8fef8acf3c94ab60e1426a0"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "cfed13e48c070c17afe2099d549731aea7aa09229c272a531a7f45b8b7748c2f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "6e24de8557b57fc96b4f395be15b997f0c76976f0a4ef461f591fc62139da232"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "6174f0c450f8b604fbf6d67701154e2bb10d0673250e7b67ad0b058aec18b809"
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
