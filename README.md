# Homebrew tap for KubeMask and git-yday

## KubeMask

[KubeMask](https://github.com/wonderg/kubemask) is your privacy layer between AI assistants and Kubernetes. Inspect Services and workload health locally without pasting production YAML into a chat.

The [formula](Formula/kubemask.rb) supports macOS and Linux on ARM64 and x86-64. It checks the SHA-256 digest of the release archive and installs the CLI and two offline examples.

```sh
brew install wonderg/tap/kubemask
kubemask --version
sample="$(brew --prefix kubemask)/share/kubemask/examples/input.yaml"
kubemask inspect "$(brew --prefix kubemask)/share/kubemask/examples/list.yaml" --output json
kubemask ask "$sample"
```

The inspection reports a Deployment scaled to zero. The second example explains a Service selector mismatch using fictional data. Both commands run offline.

**Kubernetes access is read-only.** To query a cluster, explicitly select a context and a Service.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api
```

Live inspection uses only `kubectl get` for Kubernetes API requests. It needs `get` on the named Service and `list` on Pods in that namespace. The optional `--workloads` and `--endpoints` flags add read-only lists of workload controllers and EndpointSlices. Even with `--repeat-after`, KubeMask never changes cluster resources or applies generated YAML. Live inspection cannot send data to an AI provider. See [Kubernetes permissions and privacy](https://github.com/wonderg/kubemask#optional-read-only-collection).

### Browser chat and token usage

KubeMask currently builds AI prompts for Service and Pod label mismatches. With v0.6.0 or later, use `chat` to prepare a fictional comparison and `decode` to restore names locally. Both commands run offline. Omit `--out` for stdout.

Review [what the prompt reveals](https://github.com/wonderg/kubemask/blob/main/SECURITY.md#before-sharing) before sharing it. Keep the original file, session and decoded output private. Use fresh filenames for each export.

```sh
kubemask chat "$sample" --compact --usage --out prompt.txt --session case.key
# Copy only the reviewed prompt into chat and save the reply as answer.txt.
kubemask decode "$sample" --session case.key --reply answer.txt
```

Compact mode preserves the selector comparison. `--usage` shows local estimates on stderr and available provider counts on explicit sends. See [token budgets and limits](https://github.com/wonderg/kubemask#compare-prompt-sizes-and-token-usage).

### Optional AI providers

To preview a request without starting an AI client, run `kubemask ask "$sample" --provider codex` or use `--provider claude`. Only `ask --send` contacts a provider. Review the prompt before you confirm. See [supported providers](https://github.com/wonderg/kubemask#direct-api-and-ollama-providers).

### Warning Events

With KubeMask v0.4.0 or later, add `--events` to include counts of related Warning Events.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api --workloads --events
```

This optional read needs `list` on Events in the selected namespace. Kubectl reads namespace warnings, which may contain sensitive text. KubeMask matches object references locally and reports counts by approved reason, omitting messages and names. See [Event scope and status values](https://github.com/wonderg/kubemask#inspect-warning-events).

### Backend and EKS diagnostics

With v0.5.0 or later, use `--diagnose` for local container, restart and rollout evidence. Try the bundled sample offline or select an existing Service.

```sh
kubemask inspect "$(brew --prefix kubemask)/share/kubemask/examples/list.yaml" --diagnose
kubemask inspect --live --context lab --service checkout-prod/payments-api --diagnose --workloads --endpoints
```

For Amazon EKS, add `--eks --aws-profile example --aws-region us-east-1 --eks-cluster lab` to a live command. KubeMask checks the local context endpoint against EKS before reporting cluster and managed add-on health. The separate `--eks-nodegroups` option reads only individual assigned Nodes and linked managed groups. These checks use existing access and require no resources in the cluster. See [permissions, privacy and limits](https://github.com/wonderg/kubemask#optional-amazon-eks-health).

### Verification and updates

The macOS and Linux install jobs verify the installed executable against the KubeMask release workflow, then run the formula tests. For local checks, follow the [signed build verification instructions](https://github.com/wonderg/kubemask/blob/main/SECURITY.md#verify-a-release).

Use `brew upgrade wonderg/tap/kubemask` to update or `brew uninstall wonderg/tap/kubemask` to remove it.

## git-yday

Install [git-yday](https://github.com/wonderg/git-yday) on Apple silicon macOS or x86-64 Linux.

```sh
brew install wonderg/tap/git-yday
git yday --version
```

The [formula](Formula/git-yday.rb) installs a prebuilt [release binary](https://github.com/wonderg/git-yday/releases), verifies its SHA-256 checksum and generates completions for Bash, Zsh and Fish. Use Git from the macOS command line tools or install Git through Homebrew on Linux.

```sh
git yday standup ~/Code
git yday dashboard ~/Code
```

To update or uninstall, use `brew upgrade wonderg/tap/git-yday` or `brew uninstall wonderg/tap/git-yday`. If a manual copy takes precedence, check `type -a git-yday` before changing PATH.
