# Releasing Roastnode

Roastnode is developed on the private Gitea origin and mirrored to GitHub. GitHub is the public release authority because GitHub Releases, GHCR, OIDC, Sigstore, and artifact attestations fit together without storing long-lived signing keys.

## Workflow Split

- Gitea runs `.gitea/workflows/ci.yml` for normal Rails checks and comparative source SBOM uploads.
- Gitea runs [Release source SBOMs](../.gitea/workflows/source-sbom.yml) independently on release tags for the private Exodos production inventories.
- GitHub runs `.github/workflows/source-sbom.yml` and `.github/workflows/release-container.yml` for release supply-chain artifacts only.
- GitHub does not run duplicate Rails CI. The source SBOM and release workflows are separate from CI because they need GitHub Releases, GHCR, OIDC, Sigstore, and GitHub artifact attestations.
- GitHub workflows include a `github.server_url == 'https://github.com'` guard so a Gitea runner that notices `.github/workflows` does not try to publish images or upload SBOMs.
- Gitea push mirroring syncs commits, branches, and tags. The release workflow creates or updates GitHub Release objects on GitHub.

## Required GitHub Settings

Configure these in the mirrored GitHub repository:

- Secret `EXODOS_API_TOKEN`: exodos.io API token.
- Variable `EXODOS_INVENTORYROOT_ID`: exodos.io inventory root UUID for source SBOM uploads.
- Variable `EXODOS_INVENTORYROOT_SPDX_ID`: exodos.io inventory root UUID for SPDX uploads.
- Variable `EXODOS_INVENTORYROOT_CDX_ID`: exodos.io inventory root UUID for CycloneDX uploads.
- Optional `EXODOS_POSTGRES_INVENTORYROOT_CDX_ID` and `EXODOS_POSTGRES_INVENTORYROOT_SPDX_ID` select dedicated database inventories. Unset variables skip the corresponding database upload while preserving the release assets and application uploads.
- Optional variable `EXODOS_API_URL`: defaults to `https://api.exodos.io`.

Optional private deploy webhook:

- Secret `GITEA_DEPLOY_WEBHOOK_URL`: private downstream workflow webhook URL.
- Secret `GITEA_TOKEN`: token sent as `Authorization: token ${GITEA_TOKEN}`.
- Secret `GITEA_DEPLOY_REF`: downstream ref to dispatch, for example `master`.

When all three secrets are configured, the release workflow posts the digest-pinned image as `inputs.roastnode_image` after the GHCR image and GitHub Release assets exist. The image value includes both tag and digest, for example `ghcr.io/d33pjs/roastnode:v1.2.3@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa`. If any secret is missing, release publishing continues and the webhook step logs only a safe skip message.

GHCR publishing uses the built-in `GITHUB_TOKEN`. Keyless cosign signing and GitHub artifact attestations use GitHub OIDC, so no cosign private key is required.

The Gitea push mirror token for GitHub needs permission to update workflow files. For a classic GitHub token this means including the `workflow` scope in addition to repository write access.

If GitHub is still private, artifact attestations may require a GitHub plan that supports private/internal attestations. Public repositories can use the public Sigstore path.

## Required Gitea Settings

### CI and staging

The existing CI workflow uses the following Gitea settings for comparative uploads. Keep `EXODOS_API_URL` pointed at staging for this workflow.

- Secret `EXODOS_API_TOKEN`: exodos.io API token.
- Optional variable `EXODOS_API_URL`: defaults to `https://api.exodos.io`.
- Variable `EXODOS_INVENTORYROOT_SYFT_SPDX_ID`: inventory root UUID for Syft SPDX source SBOM uploads.
- Variable `EXODOS_INVENTORYROOT_SYFT_CDX_ID`: inventory root UUID for Syft CycloneDX source SBOM uploads.
- Variable `EXODOS_INVENTORYROOT_CDX_CDX_ID`: inventory root UUID for cdxgen CycloneDX source SBOM uploads.
- Variable `EXODOS_INVENTORYROOT_MIKEBOM_SPDX_ID`: inventory root UUID for Waybill SPDX 3.0.1 source SBOM uploads.
- Variable `EXODOS_INVENTORYROOT_MIKEBOM_CDX_ID`: inventory root UUID for Waybill CycloneDX 1.6 source SBOM uploads.

Waybill is the renamed successor to mikebom. The two Gitea variable names retain
`MIKEBOM` so existing repository configuration keeps working. The workflow pins
both Waybill and cdxgen releases and verifies their published SHA-256 hashes
before executing either downloaded binary. All external GitHub and Gitea Actions
are pinned to immutable commit SHAs, with readable release-version comments kept
beside the pins for review and Dependabot updates.

### Production release source SBOMs

On a `vX.Y.Z` tag, Gitea generates a CycloneDX report per tool from a clean Git archive of the tagged commit. Each inventory version matches the tag. A manual **Release source SBOMs** run on `main` uses `sha-<full commit>`. Ordinary branch pushes and pull requests do not trigger this workflow.

Set the repository secret `ROASTNODE_EXODOS_API_TOKEN` to a token with upload access to the three production inventories. Configure a separate repository variable for each inventory root UUID.

| Generator | Gitea variable |
| --- | --- |
| cdxgen | `ROASTNODE_EXODOS_CDXGEN_INVENTORYROOT_ID` |
| Syft | `ROASTNODE_EXODOS_SYFT_INVENTORYROOT_ID` |
| BOMetheus | `ROASTNODE_EXODOS_EBM_INVENTORYROOT_ID` |

The optional BOMetheus job needs its inventory root and the shared Gitea owner variables `EBM_BINARY_URL` and `EBM_BINARY_SHA256`. For private packages, set the repository secret `ROASTNODE_PACKAGE_READ_TOKEN` with `read:package` access. Only the download step receives it. Authenticated downloads require a commit-pinned Linux amd64 package under the same Gitea server and owner. Each job verifies the generator's SHA-256 before execution.

Only the upload steps receive the production API token. They always send to `https://api.exodos.io/api/v1/boms/inventory/bom/upload`, ignoring the staging URL and credentials. Each report must match the application, version and generator and contain the Rails gem. With both token and root absent, the job skips upload. Partial upload settings or a non-2xx response fail that job independently of the other generators and GitHub release.

Run `bash test/cli/source_sbom.sh` and `bash test/cli/bometheus_download.sh` for offline checks. To generate a report locally, run `script/source-sbom syft` with Syft and jq installed, or substitute `cdxgen` or `bometheus`. Local generation writes to `tmp/` without uploading.

## GitHub Source SBOMs

The manually dispatched GitHub source SBOM workflow runs these steps:

1. Build a source archive from the mirrored commit.
2. Generate `roastnode-source-<sha>.spdx.json`.
3. Create a GitHub SBOM attestation for the source archive.
4. Upload the SBOM to exodos.io with tags:
   - `roastnode`
   - `source`
   - `main`
   - `sha-<commit>`
   - unique `latest-source`

If exodos.io settings are missing, the workflow keeps the SBOM artifact but skips the external upload.

## Release Steps

1. Make sure `main` is green on Gitea.
2. Choose a semver tag such as `v0.1.0`.
   - Roastnode uses `vX.Y.Z`, with `X` up to 2 digits, `Y` up to 3 digits, and `Z` up to 4 digits.
   - Unless the release is explicitly called a minor release, increment `Z` by 1 from the latest release tag.
   - Example: `v0.9.9` is followed by `v0.9.10`.
3. Tag the exact commit you want to release:

   ```bash
   git tag -a v0.1.0 -m "Release v0.1.0"
   git push origin v0.1.0
   ```

   Put the public changelog in the annotated tag message. The release workflow uses `--notes-from-tag`, so GitHub publishes that changelog with the digest and SBOM assets before release immutability takes effect. A request to deploy authorizes publishing the changelog and tag. For tag-only requests, obtain changelog approval unless the user already approved it or waived review.

4. Confirm Gitea mirrored the tag to GitHub.
5. Confirm the GitHub `Release Container` workflow starts automatically from the mirrored tag.
6. The automatic tag run publishes the GitHub Release after attaching generated assets. This is required when GitHub release immutability is enabled, because published immutable releases cannot accept new or replacement assets.
7. The GitHub `Release Container` workflow will:
   - Build the database on native AMD64 and ARM64 runners, then assemble its multi-platform index and build the Rails images for both CPUs.
   - Bake the release tag into the image as the default `ROASTNODE_VERSION`.
   - Push the image to GHCR.
   - Apply `vX.Y.Z`, `X.Y.Z`, `X.Y`, `latest` for stable releases, and `sha-<short-commit>` tags.
   - Pull each platform manifest by digest and test the production Compose services with disposable PostgreSQL and storage volumes.
   - Generate SPDX and CycloneDX container SBOMs and check Wolfi, the native media libraries and every copy of Psych.
   - Sign the image digest with keyless cosign.
   - Create GitHub provenance and SBOM attestations.
   - Attach the SBOMs and an image digest file to the GitHub Release.
   - Upload the container SBOMs to exodos.io with tags `roastnode`, `container`, the release tag, the commit SHA, and unique `latest-container`.

If you need to rebuild or inspect a release before publication, run the workflow manually with `release_tag` set to the existing tag. Leave `publish_release` enabled for the normal path, or disable it to keep the GitHub Release as a draft while you inspect the attached assets. Do not publish the release before the assets are attached when release immutability is enabled.

## Verifying a Release

The Dockerfile pins the Wolfi multi-platform index and checks the Ruby patch against the version tracked in `.ruby-version`. Release builds refresh signed Wolfi packages by bypassing the `base` cache. The runtime starts from an empty filesystem with glibc, Ruby, production gems, the APK database and the media libraries. The previous Debian build and its matching configuration are available in Git at `8007242`.

When updating Ruby, verify Wolfi still publishes the selected patch for both architectures. Match the bundled Psych version and the Wolfi Psych gem to the lockfile. The build removes Ruby's older fallback files before assembling the final layers. Check the checksums in `Dockerfile` and the versions and license names in `deploy/build-media` together when upgrading libvips or cgif. These libraries are built from source for GIF encoding and the other supported raster variants. Follow upstream security releases separately. Syft reads their ELF metadata, but an OS package scan alone cannot establish their patch status.

BuildKit produces per-platform SBOM attestations. The two existing Syft release files and their Exodos upload targets keep the same names and scope. The release workflow checks both formats with `script/check-container-sbom.jq`. When interpreting scans, [Trivy's Wolfi coverage](https://trivy.dev/docs/v0.74/guide/coverage/os/wolfi/) excludes unfixed OS vulnerabilities that [its Debian coverage](https://trivy.dev/docs/v0.74/guide/coverage/os/debian/) includes.

PostgreSQL is compiled from a checksum-pinned upstream tarball. For each [PostgreSQL security release](https://www.postgresql.org/support/security/), review the checksum, version, package note and SBOM gate in `deploy/postgres/Dockerfile` and the release workflow together. Validate the server version and both architectures. Treat upstream advisories as authoritative for this source build. Trivy does not provide complete coverage for custom binaries.

The database index is tagged `postgres-vX.Y.Z` in the same repository. Verify both digests in the release file with Cosign and GitHub attestations. The release includes separate PostgreSQL SPDX and CycloneDX reports. Keep the application Exodos inventories separate from database inventories. The one-time initializer builds locally from the exact selected database image and adds a shell and locale utility for `initdb`. It never runs in the long-lived service.

To exercise both platforms locally, use Docker with BuildKit, Compose v2 with `!reset` support and emulation for the other CPU.

```bash
for arch in amd64 arm64; do
  docker buildx build --platform "linux/$arch" --pull --no-cache-filter base --load -t "roastnode:check-$arch" .
  docker buildx build --platform "linux/$arch" --load -t "roastnode:db-$arch" deploy/postgres
  bash test/cli/container.sh "roastnode:check-$arch" "roastnode:db-$arch"
done
```

The test uses an isolated Compose project with temporary credentials, an internal network and no published ports. It checks HTTP, CSS, image transformations, a queued backup, database persistence across container replacement and restore into empty volumes. See [production self-hosting](production-self-hosting.md#postgresql-image-and-volume) for volume compatibility.

The GitHub release runner configures Google's public Docker Hub cache (`mirror.gcr.io`) before QEMU/Buildx setup, preserving any existing Docker daemon settings. QEMU and the BuildKit bootstrap image use explicit, digest-pinned cache references because the runner's default pull still fell back to rate-limited Docker Hub despite the daemon mirror setting. These two startup images must remain available at their pinned cache digests; refresh the pins from verified pulls if Google evicts them. BuildKit uses the cache for Dockerfile frontend/base-image pulls, with canonical Docker Hub as the fallback for cache misses. Cache hits avoid shared GitHub-runner anonymous pull quotas without adding registry credentials; cache misses can still encounter Docker Hub's quota. See [Google's cache documentation](https://docs.cloud.google.com/artifact-registry/docs/pull-cached-dockerhub-images).

If an already-tagged release fails before building because of a runner/registry setup issue, fix the workflow on `main` and manually dispatch `release-container.yml` from `main` with that existing `release_tag`. The checkout step still builds the exact tag's application commit, and the image revision label plus digest asset's `source_sha` explicitly record that commit. GitHub-generated provenance uses the dispatch's OIDC ref/SHA, so verify `--source-digest` against the workflow's dispatched `main` commit and its actual workflow identity, then independently inspect BuildKit provenance/materials, image revision, and digest asset against the release tag. Keep the original tag unchanged. See [GitHub's provenance implementation](https://raw.githubusercontent.com/actions/toolkit/main/packages/attest/src/provenance.ts).

If Gitea CI fails in **Install packages** before checkout with invalid signatures across every APT repository, check the CI host's free disk space first. A full Docker host can produce misleading signature errors. Recover space from unused build cache and older dangling images, then rerun CI before tagging; this failure does not establish an application or signing-key defect.

Prefer the digest from the release asset `roastnode-image-vX.Y.Z.txt`.

```bash
IMAGE="ghcr.io/OWNER/roastnode@sha256:REPLACE_WITH_DIGEST"
REPO="OWNER/roastnode"
TAG="v0.1.0"

cosign verify \
  --certificate-identity "https://github.com/${REPO}/.github/workflows/release-container.yml@refs/tags/${TAG}" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  "${IMAGE}"

gh attestation verify "oci://${IMAGE}" -R "${REPO}"
```

For a manually dispatched rebuild, verify against the workflow identity shown by `cosign verify` or the GitHub attestation output before trusting it for production.

## License

Roastnode is licensed as `AGPL-3.0-only`. In practical terms for this project: if someone modifies Roastnode and runs that modified version for users over a network, the AGPL expects those users to have access to the corresponding modified source. This is a project policy note, not legal advice.
