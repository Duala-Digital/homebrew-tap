default:
    @just --list

# Link this tap, mirror GitLab assets to GitHub, and publish the verified formula.
release version: link (mirror-assets version) (publish-formula version)

# Mirror verified GitLab binaries to GitHub independently of formula publication.
mirror-assets version:
    scripts/upload-assets {{quote(version)}}

[doc("Update the formula from public GitHub release assets and verify it.")]
bump version: (_bump version) check

[private]
_bump version:
    scripts/bump-formula {{quote(version)}}

[doc("Update the formula, then commit and push it after confirmation.")]
publish-formula version: (bump version)
    @edited=$(git diff --quiet -- Formula/printcat.rb || echo yes); \
     unpushed=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo 0); \
     if [ -z "$edited" ] && [ "$unpushed" = "0" ]; then \
       echo "Formula/printcat.rb already points at {{version}} and is pushed; nothing to release."; \
       exit 0; \
     fi; \
     if [ -n "$edited" ]; then \
       git --no-pager diff -- Formula/printcat.rb; \
     fi; \
     if [ "$unpushed" != "0" ]; then \
       echo; echo "Committed but not yet pushed:"; \
       git --no-pager log --oneline @{u}..HEAD; \
     fi; \
     printf '\nCommit and push this to duala-digital/homebrew-tap? [y/N] '; \
     read -r reply; \
     case "$reply" in \
       [yY]|[yY][eE][sS]) ;; \
       *) echo "Aborted. Any formula edit is left in your working tree."; exit 1 ;; \
     esac; \
     if [ -n "$edited" ]; then \
       git commit -m "printcat {{version}}" -- Formula/printcat.rb; \
     fi; \
     git push

# Lint and audit the formula. `brew audit` resolves the formula through the tap
# rather than from a path, so it reads whichever checkout brew has registered.
# Refuse to run when that is not this one, because auditing a stale clone would
# report success for a formula nobody changed.
[doc("Run brew style and brew audit against the formula.")]
check:
    @resolved="$(brew formula duala-digital/tap/printcat 2>/dev/null)"; \
      expected="$(pwd)/Formula/printcat.rb"; \
      test "$resolved" -ef "$expected" || { \
        echo "brew reads ${resolved:-no registered tap}, not $expected."; \
        echo "Run 'just link' so brew resolves this working tree."; \
        exit 1; }
    brew style Formula/printcat.rb
    brew audit --strict --online duala-digital/tap/printcat

# Install and test the packaged binary.
[doc("Install the packaged printcat binary and run its test block.")]
verify:
    brew install duala-digital/tap/printcat
    brew test duala-digital/tap/printcat

# Point Homebrew at the local checkout for formula development.
[doc("Point brew at this working tree instead of its GitHub clone.")]
link:
    @set -eu; brew_repo=$(brew --repo); target="$brew_repo/Library/Taps/duala-digital/homebrew-tap"; \
      if [ "$target" -ef "$(pwd)" ]; then exit 0; fi; \
      if [ -e "$target" ] && [ ! -L "$target" ]; then echo "Run brew untap duala-digital/tap before linking"; exit 1; fi; \
      if [ -L "$target" ]; then rm "$target"; fi; \
      mkdir -p "$(dirname "$target")"; \
      ln -s "$(pwd)" "$target"; \
      resolved="$(brew formula duala-digital/tap/printcat 2>/dev/null)"; \
      test "$resolved" -ef "$(pwd)/Formula/printcat.rb" || { \
        echo "link failed: brew reads ${resolved:-nothing}"; exit 1; }; \
      echo "duala-digital/tap now reads $(pwd)"

# Restore brew's own clone of this repository from GitHub.
[doc("Restore brew's GitHub clone of the tap.")]
unlink:
    @target="$(brew --repo)/Library/Taps/duala-digital/homebrew-tap"; if [ -L "$target" ]; then rm "$target"; fi
    brew tap duala-digital/tap
