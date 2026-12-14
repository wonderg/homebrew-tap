# Homebrew tap for git-yday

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
