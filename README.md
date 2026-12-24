# Homebrew tap for Agenity

[Agenity](https://github.com/agenity-org/agenity) is a runtime and dashboard for teams of AI coding agents. It was called chepherd until June 2026.

```bash
brew tap agenity-org/agenity
brew install agenity
agenity version
```

`brew upgrade agenity` brings a newer version.

**You installed `chepherd` from here before?** That was version 0.2.0, which gets no repairs any more. Move the tap to its new address:

```bash
brew uninstall chepherd
brew untap chepherd/chepherd
brew tap agenity-org/agenity
brew install agenity
```

The command `chepherd` still works.

License: MIT. The formula is changed by hand after each release of Agenity; the check in this repository installs it on macOS and Linux.
