class Kubemask < Formula
  desc "Inspect Kubernetes Services and create fictional selector examples"
  homepage "https://github.com/wonderg/kubemask"
  version "0.5.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "6123122a0ac2da1b9878e7cf30d673af84fd909d4c37e3fcc763b531e029ff10"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "e26c031fe65d3b8384c13b6d9b0597d558e3e5e9917709e9056cb15eadbe3b30"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "dd6ad267b11073b6d467a87847993182588da30d9e531fe3ba874428450b964d"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "def2ac9a86c059b700f48acb6ad3c074abdc40c064bc8a57d23def3f99b8686a"
    end
  end

  def install
    bin.install "kubemask"
    pkgshare.install "examples"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubemask --version")
    help = shell_output("#{bin}/kubemask inspect --help")
    assert_match "--events", help
    assert_match "--diagnose", help
    assert_match "--eks-nodegroups", help
    sample = pkgshare/"examples/input.yaml"
    list = pkgshare/"examples/list.yaml"
    report = JSON.parse(shell_output("#{bin}/kubemask inspect #{list} --output json"))
    refute report.key?("events")
    refute report.key?("diagnosis")
    diagnosed = JSON.parse(shell_output("#{bin}/kubemask inspect #{list} --diagnose --output json"))
    assert_equal 0, diagnosed.dig("diagnosis", "affectedPods")
    refute diagnosed.key?("eks")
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
