class Kubemask < Formula
  desc "Inspect Kubernetes Services and create fictional selector examples"
  homepage "https://github.com/wonderg/kubemask"
  version "0.6.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "24b6bc106af6e7b9ac01d3e31f9e006dcd4a6e1b9b893979cf5bcd6fc9e44963"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "358c88d520e00ca9b5c7b86c58525be601b46b24500b27a819afa291e715b9b6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "59d31d5346d1572d78728b966c37cc3723148fd6c2e9da03f88c89e89501114e"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "114667f10692814b55d15cac5c8c9a7c10717d156d34b57339d8b5ad5742d1a7"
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
