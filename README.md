# Homebrew tap for KubeMask and git-yday

## KubeMask

[KubeMask](https://github.com/wonderg/kubemask) is your privacy layer between AI assistants and Kubernetes. Inspect Services and workload health locally without pasting production YAML into a chat.

The [formula](Formula/kubemask.rb) supports macOS and Linux on ARM64 and x86-64. It checks the SHA-256 digest of the release archive and installs the CLI and two offline examples.

To upgrade an existing Homebrew installation, run `brew upgrade wonderg/tap/kubemask`. For a new installation, use the following command.

```sh
brew install wonderg/tap/kubemask
```

Check the version and try both examples offline.

```sh
kubemask --version
examples="$(brew --prefix kubemask)/share/kubemask/examples"
sample="$examples/input.yaml"
kubemask inspect "$examples/list.yaml" --output json
kubemask ask "$sample"
```

The inspection reports a Deployment scaled to zero. The second example explains a Service selector mismatch using fictional data. Both commands run offline.

### Supply a missing namespace

With [v0.8.0](https://github.com/wonderg/kubemask/releases/tag/v0.8.0) or later, use `--namespace` (`-n`) when a file or stdin omits `metadata.namespace`. Try it with the bundled example. This command removes the namespace from the stream and leaves the file unchanged.

```sh
list="$(brew --prefix kubemask)/share/kubemask/examples/list.yaml"
sed 's/namespace: lab, //g' "$list" | kubemask inspect -n lab -
```

Expect zero matches among two Pods. KubeMask rejects conflicting namespaces. If you use `-n` with `chat`, repeat it with `decode`.

### Optional live inspection

**Kubernetes access is read-only.** To query a cluster, explicitly select a context and a Service.
The `--service` value includes the namespace. Omit `-n` with `--live`.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api
```

Live inspection uses only `kubectl get` for Kubernetes API requests. It needs `get` on the named Service and `list` on Pods in that namespace. The optional `--workloads` and `--endpoints` flags add read-only lists of workload controllers and EndpointSlices. Even with `--repeat-after`, KubeMask never changes cluster resources or applies generated YAML. Live inspection cannot send data to an AI provider. See [Kubernetes permissions and privacy](https://github.com/wonderg/kubemask#optional-read-only-collection).

### Browser chat and token usage

KubeMask currently builds AI prompts for Service and Pod label mismatches. With v0.6.0 or later, use `chat` to prepare a fictional comparison and `decode` to restore names locally. Both commands run offline. Omit `--out` for stdout.

Review [what the prompt reveals](https://github.com/wonderg/kubemask/blob/main/SECURITY.md#before-sharing) before sharing it. Keep the original file, session and decoded output private. Use fresh filenames for each export.

```sh
sample="$(brew --prefix kubemask)/share/kubemask/examples/input.yaml"
kubemask chat "$sample" --compact --usage --out prompt.txt --session case.key
```

Copy only the reviewed contents of `prompt.txt` into chat. Save the reply as `answer.txt`, then decode it locally.

```sh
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

With v0.5.0 or later, use `--diagnose` for container, restart and rollout evidence. Try the bundled sample offline.

```sh
kubemask inspect "$(brew --prefix kubemask)/share/kubemask/examples/list.yaml" --diagnose
```

To read from a cluster, choose a context and Service.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api --diagnose --workloads --endpoints
```

For Amazon EKS, add `--eks --aws-profile example --aws-region us-east-1 --eks-cluster lab` to a live command. KubeMask checks the local context endpoint against EKS before reporting cluster and managed add-on health. The separate `--eks-nodegroups` option reads only individual assigned Nodes and linked managed groups. These checks use existing access and require no resources in the cluster. See [permissions, privacy and limits](https://github.com/wonderg/kubemask#optional-amazon-eks-health).

### Verification and updates

The macOS and Linux install jobs verify the installed executable against the KubeMask release workflow, then run the formula tests. For local checks, follow the [signed build verification instructions](https://github.com/wonderg/kubemask/blob/main/SECURITY.md#verify-a-release).

If `kubemask --version` still shows an older version after an upgrade, run `type -a kubemask` to check which executable your shell finds first. To remove the formula, run `brew uninstall wonderg/tap/kubemask`.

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
