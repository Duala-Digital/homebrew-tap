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

1. In the Desktop monorepo, `just desktop release X.Y.Z` builds the Linux
   x86-64 archive in Docker and attaches it and its SHA-256 checksum to the
   private GitLab release. For an existing tag and release, use
   `just desktop packaging linux release X.Y.Z`.

2. From this tap checkout, mirror the binaries to GitHub:

   ```sh
   just release X.Y.Z
   ```

   Authenticate `glab` for read access to the Desktop project and `gh` for
   write access to this tap. The recipe uses `jq` and `shasum` to read the
   asset list and verify each archive before creating or updating the GitHub
   release. It downloads into a temporary directory. Identical GitHub uploads
   are skipped. macOS builds are deferred.

3. Update and publish the formula from the tap checkout:

   ```sh
   just link
   just publish-formula X.Y.Z
   ```

   The `publish-formula` recipe downloads the public GitHub assets, verifies their
   executable formats and checksums, and updates the formula for the available
   platforms. It runs Homebrew style and audit before prompting to commit and
   push. Run `just bump X.Y.Z` to stop after verification. Run `just verify`
   to install and test on Linux x86-64.

Existing users can run `brew update` and `brew upgrade printcat`.
