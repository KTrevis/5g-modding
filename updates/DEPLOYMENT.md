# Kanto releases

The [release workflow](../.github/workflows/release.yml) runs on GitHub-hosted
Ubuntu and Apple Silicon macOS machines. Only the publisher needs this setup.
Keep physical game images, local caches, signing keys and debugging symbols out of Git.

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
5. On main, run **Actions → Kanto release → Run workflow → check**. This builds
   the five installers and the web client. It uploads temporary Actions artifacts
   without updating the production manifest, Pages site or GitHub Releases.
   Treat those artifacts as public. Inspect all jobs before the first release.

The installer populates these environment secrets through standard input.

| Name | Source and scope |
| --- | --- |
| KANTO_CONFIG | Existing channel, public reporting DSN, Android certificate, relay, SSH host pin and input checksum |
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
To revoke access remove the two kanto-INPUTS and kanto-PUBLISH key entries
from the server and delete the corresponding secrets.

## Publish

Commit launcher notes in [changelog.json](changelog.json) with
`python3 updates/changelog.py "Short player-facing change."`. Review the
five-page history with `python3 updates/changelog.py`. Check [engine.json](engine.json)
and the [mod list](mods.txt) before tagging.

For the initial launch only, select **Run workflow → first** on main.
This runs the offline checks, all five native builds and the web build.
It verifies the uploaded draft against the tested installers before publishing
`v1.0.0`. The same run updates the VPS and Pages. A failed check blocks publication.
Inspect any incomplete draft before retrying. Never overwrite an existing asset.

For later versions, publish a stable GitHub Release from main with a numeric tag such as `v1.2.3`.
Drafts and prereleases do not deploy. The release page is visible while builds
run. The workflow verifies installer digests on GitHub, uploads signed update
packages over SSH, checks the live manifest, then deploys the validated site to
Cloudflare Pages. The wiki uses the specific release tag. The existing launcher
continues to fetch signed hash-addressed packages from the VPS without redirects.
Previous downloads are left in place for old links.

Use **Run workflow → content** on main for content and web changes after the
first successful full release. It preserves the previous native packages.
Run `./scripts/release/deploy relay` separately to change the multiplayer service.
Use `./scripts/release/deploy --help` for local builds and manual recovery.

## Recovery

Re-run failed jobs while their two-day artifacts still exist. Identical GitHub
assets are reused. A different asset requires a new tag. If the manifest check
fails after upload, inspect the published version with
`./scripts/release/deploy changelog` before retrying. Re-run only the Pages job
if that was the failure. Never reset an Android version or replace a signing
key to repair a deployment. For rollback, release a reverted commit under a new
tag with a higher revision. The receiver uses the existing deployment lock and
replaces the manifest only after the package checks pass.
