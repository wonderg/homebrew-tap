class Kubemask < Formula
  desc "Inspect Kubernetes Services and create fictional selector examples"
  homepage "https://github.com/wonderg/kubemask"
  version "0.6.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "4e864f95f52871ae6e8a43c66c7254be54aa2145d02ff9e683de6982e75cf64e"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "fa67cedd2b6f9140541646f75bc3aaebedc27fc7b547599d1904c418e62f0ee6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "0c2c75a494329eb1dec84a6d7c81831aa14c6aa162b32f48fb5da0f3a59a4c7e"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "4762a6216a015421a7b997772b07ae58b66404557ac86afa6d0bc2da3622664a"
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

    prompt = shell_output("#{bin}/kubemask chat #{sample} --compact --session local.key --usage 2>stats.txt")
    assert_match "estimated input=", (testpath/"stats.txt").read
    refute_match "estimated input=", prompt
    assert_match "exceeds input budget", shell_output("#{bin}/kubemask chat #{sample} --max-input-tokens 1 2>&1", 1)
    refute_match "payments", prompt
    service = prompt[/service-[a-f0-9]{12}/]
    refute_nil service
    (testpath/"answer.txt").write "Check #{service}"
    decoded = shell_output("#{bin}/kubemask decode #{sample} --session local.key --reply answer.txt")
    assert_equal "Check payments-api", decoded.strip

    system bin/"kubemask", "reproduce", sample, "--out", "pair"
    mismatch = (testpath/"pair/mismatch.yaml").read
    control = (testpath/"pair/control.yaml").read
    refute_match "payments", mismatch
    refute_equal mismatch, control
  end
end
