# PrintCat Homebrew tap

Install [PrintCat Desktop](https://printcat.io) with Homebrew:

```sh
brew install duala-digital/tap/printcat
printcat --version
```

Installing by the full name above grants trust to the PrintCat formula. To trust
all current and future packages and commands from Duala Digital and install by
short name, run:

```sh
brew tap duala-digital/tap
brew trust duala-digital/tap
brew install printcat
```

The 0.5.0 formula packages the Linux x86-64 binary. Each archive contains the
executable with its embedded web interface and printer profiles. Homebrew checks
its SHA-256 digest before installation.

## Publish a Desktop release to Homebrew

1. In the Desktop monorepo, `just desktop release X.Y.Z` builds the Linux
   x86-64 archive in Docker and attaches it and its SHA-256 checksum to the
   private GitLab release. For an existing tag and release, use
   `just desktop packaging linux release X.Y.Z`.

2. On each release machine, trust the tap once so Homebrew can audit its
   formula before publication:

   ```sh
   brew trust duala-digital/tap
   ```

   From this tap checkout, run:

   ```sh
   just release X.Y.Z
   ```

   The command saves any existing Homebrew clone and links this checkout automatically.
   Run `just unlink` to restore the previous tap. The release mirrors checksum-verified
   archives from GitLab to GitHub, and updates the formula. It runs Homebrew
   style and audit, then prompts before committing and pushing. Authenticate
   `glab` for read access to Desktop and `gh` for write access to this tap.

   If publication stops after the assets reach GitHub, rerun the same command.
   Matching uploads are skipped. Use `just mirror-assets X.Y.Z` to publish
   only the binaries or `just publish-formula X.Y.Z` to update a linked tap.

Existing users can run `brew update` and `brew upgrade printcat`.
