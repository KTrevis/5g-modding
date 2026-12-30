---
name: kanto-changelog
description: Write English release notes for the Kanto launcher based on the published release and the changes being shipped. Use before ./scripts/release/deploy game, the interactive Game action, or when asked to prepare notes. Skip local builds, Metaxy deployments and reports-only updates.
---

# Kanto release notes

1. Read `updates/changelog.json` and run `./scripts/release/deploy changelog` from the repository root. This verifies the public manifest signature. Use the same `--url` as the planned release if needed. The local manifest may come from a test build.
2. Compare the published `mods_git` with the sources being shipped. For a known commit, run `git log --no-merges --oneline "$base"..HEAD`, `git diff "$base" -- mods maps eidos assets updates` and `git status --short`. Check untracked files included in the package. A `-dirty` suffix means the commit alone does not describe the release. If the commit or server is unavailable, compare the last notes with verifiable changes and report any uncertainty.
3. Check which mods and platforms ship. A content-only release cannot deliver native engine changes. All platforms share the same notes, so name the affected platform when needed. Exclude unmerged work and internal changes.
4. **Write all launcher notes in English**, even when the conversation or commit messages use another language. Write one to three short sentences, each at most 56 characters. Lead with required player actions such as importing a new ROM, then playable changes and specific fixes. Avoid spoilers, jargon, commit IDs, promises and duplicate announcements. Use straight apostrophes.
5. Add a page with `python3 updates/changelog.py "First change." "Second change."`, replacing the examples with the actual notes. The tool dates the entry and keeps five pages. Edit unpublished drafts in place. Preserve recent published English pages if the branch lags behind. Never restore cleared pages or copy older non-English notes from the public manifest. Leave the file unchanged if players will see no change.
6. Review `python3 updates/changelog.py`, `git diff -- updates/changelog.json` and the deployment summary. After an authorized publication succeeds, compare `./scripts/release/deploy changelog` with the prepared page. Report differences without automatically republishing.

A request to write notes does not authorize publication.
