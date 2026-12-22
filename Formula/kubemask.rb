class Kubemask < Formula
  desc "Troubleshoot Kubernetes with AI while keeping production YAML private"
  homepage "https://github.com/wonderg/kubemask"
  version "0.8.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_arm64.tar.gz"
      sha256 "23372d17ae18de8f15c16acaf783aeba40c84283ea4c1e87ddb5760af3f481e1"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_darwin_amd64.tar.gz"
      sha256 "6afbc4f5cd6f145572fb07940bc4999ebf113d415db29e479f027ec40a81dbcf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_arm64.tar.gz"
      sha256 "da3f8680190e2e161ec59e1655e6adfda870d05f23d1e2872a86d0bde445c343"
    end

    on_intel do
      url "https://github.com/wonderg/kubemask/releases/download/v#{version}/kubemask_#{version}_linux_amd64.tar.gz"
      sha256 "02b9aea051915c6599153b0756580132b02bb30a3182e1e6fcef3dac4d8460dc"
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
    without_namespace = testpath/"without-namespace.yaml"
    without_namespace.write(list.read.gsub("namespace: lab, ", ""))
    assert_equal report, JSON.parse(shell_output("#{bin}/kubemask inspect #{without_namespace} -n lab --output json"))
    assert_match "conflicts with --namespace", shell_output("#{bin}/kubemask inspect #{list} -n other 2>&1", 1)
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
