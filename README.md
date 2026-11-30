# PrintCat Homebrew tap

Install [PrintCat Desktop](https://printcat.io) with Homebrew:

```sh
brew install duala-digital/tap/printcat
printcat --version
```

The 0.5.0 formula packages the Linux x86-64 binary. Each archive contains the
executable with its embedded web interface and printer profiles. Homebrew checks
its SHA-256 digest before installation.

## Publish a Desktop release to Homebrew

1. Build on each target machine from a clean checkout of the matching Desktop
   tag. From the tap checkout, pass the path to the private monorepo's
   `desktop` directory:

   ```sh
   just package ../receiptful/desktop
   ```

   This uses Rust, Bun and Python 3.11+ on the build machine. It writes
   `dist/printcat-<version>-<platform>.tar.gz` and smoke-tests the native binary.
   Supported archive names end in `linux-x64`, `macos-arm64` or `macos-x64`.

2. Upload the archives with the GitHub CLI authenticated for
   `duala-digital/homebrew-tap`. For example:

   ```sh
   just release 0.5.0
   ```

   This creates the tap's public `desktop-v0.5.0` GitHub release if needed,
   then attaches the matching archives from `dist/`. Pass a second argument
   to select another directory. You can run it on each build machine to add
   its archive to the same release. Identical uploads are skipped.
   The private GitLab release remains the Desktop release record.

3. Update and publish the formula from the tap checkout:

   ```sh
   just link
   just publish-formula 0.5.0
   ```

   The `publish-formula` recipe downloads the public GitHub assets, verifies their
   executable formats and checksums, and updates the formula for the available
   platforms. It runs Homebrew style and audit before prompting to commit and
   push. Run `just bump 0.5.0` to stop after verification. Run `just verify`
   to install and test on the current platform. When adding a macOS archive
   to an existing release, rerun the formula update.

Existing users can run `brew update` and `brew upgrade printcat`.
