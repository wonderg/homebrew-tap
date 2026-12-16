# Homebrew tap for KubeMask and git-yday

## KubeMask

Install [KubeMask](https://github.com/wonderg/kubemask) on macOS or Linux, on ARM64 or x86-64. The [formula](Formula/kubemask.rb) checks the SHA-256 digest of the release archive and installs the CLI and two offline examples.

```sh
brew install wonderg/tap/kubemask
kubemask --version
sample="$(brew --prefix kubemask)/share/kubemask/examples/input.yaml"
kubemask ask "$sample"
kubemask inspect "$(brew --prefix kubemask)/share/kubemask/examples/list.yaml" --output json
```

**Kubernetes access is read-only.** The examples above work offline. To query a cluster, explicitly select a context and a Service.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api
```

Live inspection runs only `kubectl get`. It needs `get` on the named Service and `list` on Pods in that namespace. The optional `--workloads` and `--endpoints` flags add read-only lists of workload controllers and EndpointSlices. Even with `--repeat-after`, KubeMask never changes cluster resources or applies generated YAML. Live inspection cannot send data to an AI provider. See [Kubernetes permissions and privacy](https://github.com/wonderg/kubemask#optional-read-only-collection).

### Warning Events

With KubeMask v0.4.0 or later, add `--events` to include counts of related Warning Events.

```sh
kubemask inspect --live --context lab --service checkout-prod/payments-api --workloads --events
```

This optional read needs `list` on Events in the selected namespace. Kubectl reads namespace warnings, which may contain sensitive text. KubeMask matches object references locally and reports counts by approved reason, omitting messages and names. See [Event scope and status values](https://github.com/wonderg/kubemask#inspect-warning-events).

### Verification and updates

The macOS and Linux install jobs verify the installed executable against the KubeMask release workflow, then run the formula tests. For local checks, follow the [signed build verification instructions](https://github.com/wonderg/kubemask/blob/main/SECURITY.md#verify-a-release).

Preview the prompt for a signed-in client with `kubemask ask "$sample" --provider codex` or `--provider claude`. Add `--send` to review and confirm a request.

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
