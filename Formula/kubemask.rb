class Kubemask < Formula
  desc "Troubleshoot Kubernetes with AI while keeping production YAML private"
  homepage "https://github.com/wonderg/kubemask"
  version "0.7.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "b36b38be2456ef36192bf975686a0b079f4863fa117bdf7854c21f4e264f9d12"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "21477f9a17fec421d1b300c5cd645f2409a66eb41fcf868d19c16b4caeb24c80"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "c737537fd25e780c749ccae15f926344e2b33576b18141be4715b055b38cf496"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "74c0c64280adf6e47d8afc19ac7aabc98d4102e0f5c71c0e7b16aa8100ded3b0"
    end
  end

  def install
    bin.install "kubemask"
    pkgshare.install "examples"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubemask --version")
    assert_match "VCS modified: false", shell_output("#{bin}/kubemask version")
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
    preview = shell_output("#{bin}/kubemask ask #{sample} --provider deepseek --model deepseek-flash")
    assert_match "Nothing sent", preview
    assert_match "https://api.deepseek.com/chat/completions", preview
    refute_match "payments", preview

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
