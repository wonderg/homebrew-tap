class Kubemask < Formula
  desc "Inspect Kubernetes Services and create fictional selector examples"
  homepage "https://github.com/wonderg/kubemask"
  version "0.4.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "3c18cf8cecb0ffeca052450ead542d64aa260dc2b9bc0c7a762e22715b94e5ac"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "3f3654570e4801bc4b7f1d9438178259d4aabe46deb478bb886bb4082013fefc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "e66bf56d5669050ff4f56cef813e64aac5168b46693812b523d135b66aff42a5"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "594a473d0486fad0afe54d5e9677843dcd37aa563ae7b59a03514700aca2938b"
    end
  end

  def install
    bin.install "kubemask"
    pkgshare.install "examples"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubemask --version")
    assert_match "--events", shell_output("#{bin}/kubemask inspect --help")
    sample = pkgshare/"examples/input.yaml"
    list = pkgshare/"examples/list.yaml"
    report = JSON.parse(shell_output("#{bin}/kubemask inspect #{list} --output json"))
    refute report.key?("events")
    assert_equal "zero_matches", report.dig("selection", "status")
    assert_equal 2, report.dig("candidates", "nearestGroups")
    assert_equal true, report.dig("templates", "allScaledToZero")
    assert_match "release=payments-v2", shell_output("#{bin}/kubemask ask #{sample}")
    assert_match "Nothing sent", shell_output("#{bin}/kubemask ask #{sample} --provider codex")
    assert_match "Nothing sent", shell_output("#{bin}/kubemask ask #{sample} --provider claude")

    system bin/"kubemask", "reproduce", sample, "--out", "pair"
    mismatch = (testpath/"pair/mismatch.yaml").read
    control = (testpath/"pair/control.yaml").read
    refute_match "payments", mismatch
    refute_equal mismatch, control
  end
end
