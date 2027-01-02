# Kanto releases

The [release workflow](../.github/workflows/release.yml) runs on GitHub-hosted
Ubuntu and Apple Silicon macOS machines. Only the publisher needs this setup.
Keep physical game images, local caches, signing keys and debugging symbols out of Git.

## Engine source and notices

Publish from a public tag that contains the exact Eidos and Aletheia trees,
local patches and build scripts used for the binaries. Link the matching
source archive next to each download, including mirrors and updates. Verify
access without authentication and keep the sources available for as long
as the binaries are offered. Check the notices in each installer against
[eidos/LEGAL.md](../eidos/LEGAL.md) before publishing.

## Configure production once

Use the trusted publishing Mac with its original Kanto settings, game assets,
Android debug keystore, JDK, Python, Node.js 24, OpenSSH and GitHub CLI. Back up
`~/.config/kanto-deploy/signing.key` and `~/.android/debug.keystore` offline.
Use the repository owner's GitHub CLI login. The installer selects that login
only for GitHub requests and leaves the active account unchanged.

1. Restrict changes to main, release tags matching `v*` and workflow files to
   trusted maintainers. Anyone who controls a production workflow can access
   its secrets. Keep release assets mutable during upload. Publishing a release
   before its assets exist cannot work with immutable releases.
2. Run `./scripts/release/configure` at the repository root to check the local
   setup. This does not publish or change the server.
3. After the repository becomes public, run
   `./scripts/release/configure --install` in a terminal. It creates the
   production environment for the main branch and v* tags. It refuses to widen
   an existing incompatible policy. OpenSSH can ask for the remembered VPS
   password through the macOS keychain. Without a terminal, setup requires
   a known host and a saved password or SSH key.
4. Open [Account API tokens](https://dash.cloudflare.com/?to=/:account/settings/api-tokens)
   for the account containing `k5-wiki`. In **Create token**, name the token
   and select **Policies → Start from scratch → Start with an Account policy**.
   Grant **Cloudflare Pages** read and write access (Edit). Choose **Continue
   to summary → Create token**. In [GitHub environments](https://github.com/KTrevis/5g-modding/settings/environments),
   open **production** and add `CLOUDFLARE_API_TOKEN` as an environment secret.
   Do not copy a Wrangler login session or a personal SSH key.

The installer populates these environment secrets through standard input.

| Name | Source and scope |
| --- | --- |
| KANTO_CONFIG | Existing channel, public reporting DSN, Android certificate, relay, SSH host pin and input checksum |
| KANTO_BUILD_KEY | Random 32-byte key in Base64, generated once by the installer for intermediate artifacts |
| KANTO_SIGNING_KEY | Original 32-byte Ed25519 key in Base64 |
| KANTO_ANDROID_KEYSTORE | Original debug keystore in Base64, checked against the live certificate |
| KANTO_INPUTS_KEY | New SSH key limited to reading the private compiler inputs |
| KANTO_PUBLISH_KEY | New SSH key limited to the update receiver |

The installer reads the Pages account from the local Wrangler cache or
`CLOUDFLARE_ACCOUNT_ID` and sets that environment **variable**. GitHub provides
the release job's short-lived token. No personal access token or Apple signing
identity is required. The IPA needs signing before installation. Android signs the release variant with
the existing debug certificate for upgrade compatibility. Plan a separate signing
migration before switching certificates.

The VPS must already serve the signed Kanto channel. The installer adds two
forced commands to the deploying user's authorized keys and places
`inputs.zip` and `receive` under `~/.kanto-updates/`, outside the public directory.
The archive contains compiler tables, launcher artwork, existing wiki sprites, installation metadata
and conversion recipes. No ROM is uploaded. Re-run the installer after changes
to the conversion recipes, source tables, Pokédex species, imported overworld sheets or local
artwork. The workflow rejects mismatching recipe fingerprints and input hashes.

To stage a recipe before changing the release branch, keep the current flat
archive intact and add the complete new export as `inputs-<fingerprint>.zip`
at its root. Use the fingerprint inside the new export. Pin the SHA-256 of
the combined private archive in `KANTO_CONFIG.inputs`. Check both revisions
on clean runners. Each reads only its own inputs. Once the new recipe is
the release baseline, a normal install returns to a single flat archive.

To revoke access remove the two kanto-INPUTS and kanto-PUBLISH key entries
from the server and delete the corresponding secrets.

## Publish

Commit launcher notes in [changelog.json](changelog.json) with
`python3 updates/changelog.py "Short player-facing change."`. Review the
five-page history with `python3 updates/changelog.py`. Check [engine.json](engine.json)
and the [mod list](mods.txt) before tagging.

Publish a stable GitHub Release from main with a numeric tag such as `v1.2.3`.
Use `gh release create "$tag" --target "$sha" --latest=false --notes-file "$notes"`
or clear **Set as the latest release** in GitHub. Otherwise the new release can
briefly take over download URLs before the guard restores the previous version.
Only the release workflow calls the offline checks. Pushes and pull requests
do not start tests. All checks and builds must pass before uploads begin.
Drafts and prereleases do not deploy. The release page is visible while builds
run. The workflow verifies installer digests on GitHub, uploads signed update
packages over SSH and checks the live manifest. The promotion job compares the
six installers and `SHA256SUMS` with the verified upload before marking the
release as Latest. Pages then deploys the wiki with permanent GitHub
`releases/latest/download/` links. The existing launcher
continues to fetch signed hash-addressed packages from the VPS without redirects.
Legacy installer URLs redirect to GitHub Releases.

Run `./scripts/release/deploy relay` separately to change the multiplayer service.
Use `./scripts/release/deploy --help` for local builds and manual recovery.

### Linux builds

Run `./scripts/release/deploy build --platform linux --platform linux-aarch64` to build both AppImages from one WASM module. Docker needs native execution or emulation for each requested architecture. CI uses separate x86_64 and ARM64 runners and caches. Both builds require glibc 2.35 or later.

The signed desktop entries are `linux-x86_64` and `linux-aarch64`. Each contains one `Kanto.AppImage`. The public downloads are `linux.AppImage` and `linux-aarch64.AppImage`, respectively. A missing ARM64 entry forces a full build. On each architecture, check the runtime and extracted `usr/bin/eidos` with `file`, then verify launch, cartridge import, graphics, sound, input and a signed update on a test channel.

## Discord announcements

To publish a release silently, add `<!-- [skip_discord] -->` on its own line
in the GitHub release notes. The comment stays hidden in the rendered notes.
The game, installers and website still deploy. Other releases announce as usual.
The announcement checks both the original and current notes. Adding the marker
during the build works until this check runs. Removing it after publication
does not undo an original opt-out on retries.

Set the production environment secret `DISCORD_UPDATES_WEBHOOK` to an incoming
webhook for Kanto's `#updates` channel. Keep the URL out of logs and Git.
After Pages succeeds, the announce job checks the latest release and webhook
destination, then posts the GitHub release body with download and release links.
Write the body in Discord-compatible Markdown. The title and links use message text. Embeds hold up to 6,000 UTF-16
units in total. Longer notes use spare message space first, then additional
messages if needed. Keep paragraphs short for clean splits. Mentions do not notify users or roles.

If only announce fails, the release is already live. Check the last confirmed
message in the job log and in Discord before retrying only that job. Each
confirmed part is recorded as a commit status for the release ID. A retry
skips recorded parts and stops if the text changed. If Discord accepted a
message but its response or the status write failed, a retry can duplicate
that part. Reconcile the channel before retrying. Never republish the release
to retry an announcement.

## Build reuse

The baseline job compares the release commit with the signed production
revision. Its summary lists the selected builds and previous downloads to reuse.
The publisher checks the previous Latest tag against that revision, verifies
the GitHub digests of reused installers and regenerates SHA256SUMS for all six.
It preserves omitted targets in the signed manifest, including their application
revisions. A production change after planning stops publication.

- Signed mod and map updates run no native jobs. Existing installers pick up
  content changes when online.
- An Android or iOS change builds that app. Shared mobile picker changes build
  both. Linux changes build both architectures. Changes to the desktop updater
  build Linux and macOS. Changes to the Windows host build Windows.
- Windows ZIP assembly changes reuse the signed engine, bootstrap and UI
  packages. The installer receives the current signed maps and scripts. The
  release checks the ZIP for duplicate files and compares every map member.
- Shared engine changes, unknown paths, incompatible clients or missing
  history trigger a full build. Use `[force_full_rebuild]` in the release body
  or `FORCE_FULL_REBUILD=true` to refresh every offline installer.

The site and browser content are packaged every time. The web game module
and shared native module can come from a successful release run at the exact
production commit. The native module is authenticated for its original run
and encrypted again for this run. Missing or expired artifacts trigger a
source build of the required module. Browser import recipes are generated
from the current checkout even when the game module is reused.

The compiler cache contains ccache results and manifests. The module and web
jobs also keep source parses keyed by parser code and input text. Each platform
and WASM variant has its own encrypted artifact, retained for seven days.
The next release tries the last successful release run. Missing, expired or
unauthenticated caches trigger a cold build. The compiler checks the source,
included headers, flags and compiler identity for each object. Check the job
summaries for timings and hit rates. Compare runs on the same runner type.

Keep `KANTO_BUILD_KEY` stable during a run. Rotate it between releases to
invalidate stored artifacts. Retry failed jobs in the original run to reuse
successful jobs. Force a full build when the download must include the new
content for offline play.

## Recovery

If promotion alone failed, retry the promotion job and its dependents.
Re-run failed jobs while their two-day artifacts still exist. Identical GitHub
assets are reused. A different asset requires a new tag. If the manifest check
fails after upload, inspect the published version with
`./scripts/release/deploy changelog` before retrying. Re-run only the Pages job
if that was the failure. Never reset an Android version or replace a signing
key to repair a deployment. For rollback, release a reverted commit under a new
tag with a higher revision. The receiver uses the existing deployment lock and
replaces the manifest only after the package checks pass.
