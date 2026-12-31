# Roastnode Dependency Audit

Reviewed on 2026-12-31 for the Wolfi runtime.

## Result

- Status: Ruby is pinned to the fixed latest stable 4.0.10. Rails and all 12 framework companion gems remain patched to 8.1.4.1. Fresh RubySec and importmap audits report zero matches.
- Ecosystems reviewed: Ruby/RubyGems, importmap-vendored JavaScript, GitHub Actions, Gitea Actions, Docker/runtime images, and downloaded CI security tools.
- Ruby packages: 137 unique locked specs: 29 Gemfile declarations, 28 locked direct specs, and 109 transitive specs. `tzinfo-data` is declared but not locked for the selected platforms.
- RubySec database commit `e65ef15100cb48e904ec8b89d86210ca56196ecc` contained 1,554 advisories on 2026-12-24. Five matched the v0.9.44 lockfile and none matched the updated lockfile. Ruby2Shell affects the interpreter and is verified separately against the upstream advisory and runtime pin.
- Advisory policy: `config/bundler-audit.yml` has no ignored advisories.
- Importmap reported no vulnerable or outdated packages. Brakeman 8.1.1 scanned Rails 8.1.4.1 with zero errors or warnings.
- `bundle outdated --strict` reported `Bundle up to date!`. BinData 3.0.1 and Marcel 2.1.0 exceed the versions their parent gems accept.

## 2026-12-31 Wolfi runtime

- Locked Psych 5.5.5 and StringIO 3.2.3 with checksums. Removed the older interpreter fallbacks, including the native extensions. Verified plain Ruby and the Rails bundle in the AMD64 and ARM64 images.
- Syft 1.58.0 identified the Wolfi packages and the custom libvips 8.19.0 and cgif 0.5.4 libraries. The release check rejects a second, outdated Psych in either SBOM format.
- Trivy 0.74.0 reported zero matches for the tested application images. [Wolfi OS coverage](https://trivy.dev/docs/v0.74/guide/coverage/os/wolfi/) excludes unfixed issues. Review source-built libraries separately and rescan the release digests as advisories change.

## 2026-12-24 Dependabot Dependency Refresh

- Updated 19 gems, including all six proposals from [#143](https://github.com/d33pjs/roastnode/pull/143) through [#148](https://github.com/d33pjs/roastnode/pull/148). Bundler selected net-ssh 8.3.0, JWT 3.5.0, net-imap 0.7.0, MessagePack 1.8.8, debug 1.13.3 and Kamal 2.13.0. All 31 changed gem archives matched the lockfile SHA-256 checksums. All 177 locked specs retain checksums across the same ten platforms.
- The new versions address advisories in [Bootsnap 1.27.1](https://github.com/rails/bootsnap/security/advisories/GHSA-g89x-j74c-fw84), [Kamal 2.13.0](https://github.com/basecamp/kamal/security/advisories/GHSA-4php-9m4f-pxp7), [RubyZip 3.9.0](https://github.com/rubyzip/rubyzip/security/advisories/GHSA-fmhr-2h97-2qjq) and RDoc 8.2.0 ([preview server](https://github.com/ruby/rdoc/security/advisories/GHSA-f2h7-gh53-jh39), [Windows documentation server](https://github.com/ruby/rdoc/security/advisories/GHSA-r7hm-9qmr-qfh4)). These are package matches. GitHub restricted access to the repository alerts API.
- Updated [RubyGems and Bundler](https://rubygems.org/gems/bundler/versions/4.1.4) to 4.1.4, [Chart.js](https://github.com/chartjs/Chart.js/releases/tag/v4.6.4) to 4.6.4, [Node.js](https://nodejs.org/dist/v26.15.1/) to 26.15.1, [cdxgen](https://github.com/cdxgen/cdxgen/releases/tag/v13.11.0) to 13.11.0 and [Cosign](https://github.com/sigstore/cosign/releases/tag/v3.1.7) to 3.1.7. Verified the Chart.js tarball against npm's SHA-512 integrity value and the tool downloads against upstream SHA-256 checksums.

## 2026-12-17 Dependabot Dependency Refresh

- Updated all ten gems proposed in Dependabot PRs [#133](https://github.com/d33pjs/roastnode/pull/133) through [#142](https://github.com/d33pjs/roastnode/pull/142). The bundle selected reline 0.8.0, io-console 0.9.6, Prism 2.3.0, date 3.7.1, URI 1.1.4, net-imap 0.6.9, JSON 3.3.1, BigDecimal 4.1.4, Bootsnap 1.27.0 and debug 1.12.0. The date, URI and debug releases supersede the proposed versions.
- Also updated action_text-trix 2.1.21, Crass 1.0.10, ERB 6.1.0, OpenSSL 4.1.0, RBS 4.3.0, Selenium WebDriver 4.55.0 and Thruster 0.1.29. All 29 changed gem archives matched the SHA-256 checksums in the lockfile across platforms.
- Updated [Syft](https://github.com/anchore/syft/releases/tag/v1.58.0), [cdxgen](https://github.com/cdxgen/cdxgen/releases/tag/v13.10.1), [Waybill](https://github.com/kusari-oss/waybill/releases/tag/v0.22.0), [BuildKit](https://github.com/moby/buildkit/releases/tag/v0.35.2) and the Ubuntu 24.04 CI runner image. Both scanner downloads matched published SHA-256 checksums. The BuildKit digest was available on the configured mirror.
- WebAuthn and tpm-key_attestation require BinData 2.x, Active Storage requires Marcel 1.x and Kamal requires net-ssh 7.x. All compatible gems are current. GitHub denied access to the repository alerts API, so advisory results cover the RubySec and importmap checks.

## 2026-12-09 Dependabot Dependency Refresh

- Updated pg to 1.7.1, JWT to 3.4.0, and image_processing to 2.3.1, which supersedes Dependabot's 2.3.0 proposal. The full bundle update also selected Action Text Trix 2.1.20, DRb 2.3.0, net-sftp 4.2.1, Prism 2.2.0, Puma 8.2.0 and Tailwind CSS 4.3.5. Bundler retained platform and checksum coverage. [pg PR](https://github.com/d33pjs/roastnode/pull/130), [JWT PR](https://github.com/d33pjs/roastnode/pull/131), [image_processing PR](https://github.com/d33pjs/roastnode/pull/132)
- Updated RubyGems and Bundler to 4.1.2 and vendored Chart.js 4.6.3 from the SHA-512-verified npm tarball. The browser bundle includes `@kurkle/color` 0.6.6. [Bundler](https://rubygems.org/gems/bundler/versions/4.1.2), [Chart.js](https://github.com/chartjs/Chart.js/releases/tag/v4.6.3)
- Updated CI to Node.js 26.15.0, ruby/setup-ruby 1.349.0, Waybill 0.20.0, and the current digest for the Ubuntu 24.04 runner image. The Waybill archive matched the publisher's SHA-256 digest. The other pinned actions and release tools matched current stable upstream releases. [Node.js](https://nodejs.org/dist/v26.15.0/), [ruby/setup-ruby](https://github.com/ruby/setup-ruby/releases/tag/v1.349.0), [Waybill](https://github.com/kusari-oss/waybill/releases/tag/v0.20.0)
- Ruby 4.0.10 and Rails 8.1.4.1 are current stable releases. PostgreSQL 17.12 is the current patch for the repository's Compose and CI defaults. The Dependabot pull requests were reviewed. GitHub restricted access to its repository alerts API, so advisory results come from the RubySec and importmap audits. [Ruby releases](https://www.ruby-lang.org/en/downloads/releases/), [PostgreSQL supported versions](https://www.postgresql.org/support/versioning/)

## 2026-12-02 Dependency Refresh

- Updated Crass 1.0.9, GlobalID 1.5.0, JWT 3.3.2, Public Suffix 7.1.0, Puma 8.1.4, RubyZip 3.7.1, WebAuthn 3.5.2, websocket-driver 0.9.2, and websocket-extensions 0.3.0. Bundler retained platform and checksum coverage.
- Updated Node.js 26.14.0, ruby/setup-ruby 1.346.0, actions/setup-node 7.2.0, cdxgen 13.9.0, Waybill 0.19.0, and Cosign 3.1.6. Refreshed the digest for Gitea's Ubuntu 24.04 runner image. Workflow actions use immutable commits and scanner downloads use published SHA-256 digests. [Node.js](https://nodejs.org/en/blog/release/v26.14.0), [cdxgen](https://github.com/cdxgen/cdxgen/releases/tag/v13.9.0), [Waybill](https://github.com/kusari-oss/waybill/releases/tag/v0.19.0), [Cosign](https://github.com/sigstore/cosign/releases/tag/v3.1.6)
- Ruby 4.0.10, Rails 8.1.4.1, Bundler 4.1.1 and Chart.js 4.6.2 already match their latest stable releases. PostgreSQL 17.12 is the current patch for the repository's development and CI major. [PostgreSQL supported versions](https://www.postgresql.org/support/versioning/)

## 2026-11-25 Dependabot Dependency Refresh

- Updated Rack to 3.2.9 and image_processing to 2.2.2, including upstream security fixes. Also updated Addressable, Bootsnap, Brakeman, JSON, JWT, net-sftp, Puma, RuboCop, RuboCop AST and Selenium WebDriver. [Rack 3.2.9](https://github.com/rack/rack/tree/v3.2.9), [image_processing 2.2.2 changelog](https://github.com/janko/image_processing/blob/v2.2.2/CHANGELOG.md)
- Updated RubyGems and Bundler to 4.1.1 and vendored Chart.js 4.6.2 from the official npm distribution. Its browser bundle includes `@kurkle/color` 0.6.6. [RubyGems releases](https://github.com/rubygems/rubygems/releases), [Chart.js 4.6.2](https://github.com/chartjs/Chart.js/releases/tag/v4.6.2)
- Refreshed ruby/setup-ruby to 1.344.0, Anchore's SBOM action to 0.24.4, Cosign Installer to 4.1.4, Cosign to 3.1.5, Buildx to 0.39.1, BuildKit to 0.35.1 and Waybill to 0.18.0. The external actions are pinned by commit, the BuildKit index by digest and the Waybill download by SHA-256.
- Ruby 4.0.10 and Rails 8.1.4.1 are the latest stable releases. PostgreSQL 17.12 is the latest patch for the installed major and needs no data-volume migration.

## 2026-11-19 Ruby2Shell Security Refresh

- **Critical, confirmed affected runtime:** Ruby 4.0.9 matches [GHSA-34m4-m9fh-gqp5](https://github.com/ruby/ruby/security/advisories/GHSA-34m4-m9fh-gqp5). The one-byte heap overflow in single-byte string case conversion can allow remote code execution through unauthenticated Rails requests; UTF-8-only assumptions are not a mitigation. Ruby 4.0.10 is both the fixed and latest stable release. See the [researcher advisory](https://verialabs.com/ruby2shell/) and [official downloads](https://www.ruby-lang.org/en/downloads/).
- Updated `.ruby-version`, the production image and setup guidance to Ruby 4.0.10. A release regression gate rejects the old 4.0.9 pin. Both production web and jobs must be replaced with the rebuilt image before remediation is complete.
- Refreshed all compatible gems: connection_pool 3.0.3, net-scp 4.2.2, parser 3.3.14.0, Puma 8.1.2, regexp_parser 2.13.4, RuboCop 1.92.3, RuboCop AST 1.53.0, Selenium 4.53.0, Thruster 0.1.28, websocket-driver 0.9.0 and websocket-extensions 0.2.0. Rails 8.1.4.1 remains the newest stable framework release.
- Updated RubyGems/Bundler to 4.1.0 and PostgreSQL defaults/CI to the current 17.12 security patch. PostgreSQL remains on major 17, with no data-volume migration. Production already reported 17.12 during the predeployment inspection.
- Updated ruby/setup-ruby to 1.342.0 at its verified immutable commit, Syft to 1.57.2, cdxgen to 13.8.0 and Waybill to 0.17.0. Scanner SHA-256 pins match both GitHub release metadata and published checksum files. Buildx 0.39.0 is now present in Docker's official setup-action release index, so its previous temporary 0.38.2 pin is advanced.
- Checked all other configured actions and tool releases against upstream metadata. Node 26.13.1 LTS, Chart.js 4.6.1, Cosign 3.1.4 and BuildKit 0.35.0 remain current stable versions. Context7 was unavailable; official advisories, registries and upstream release metadata supplied current information.
- Parent-constrained gem majors and Chart.js's upstream-bundled helper remain documented limitations; no compatibility overrides or advisory exclusions were added.

### Local Verification — 2026-11-19

- Ruby 4.0.10 / RubyGems and Bundler 4.1.0: bundle installation and strict currentness pass. All 177 platform-specific locked specs have SHA-256 coverage; all 10 lockfile platforms are retained. Bundler additionally selected generic Nokogiri and its mini_portile2 dependency.
- Rails: 1,579 tests / 15,596 assertions, no failures/errors/skips. JavaScript: 54 tests pass on Node 26.13.1. Release configuration: 6 tests / 79 assertions pass. The new runtime floor check first failed against 4.0.9 before the pin was raised.
- Browser suite: 16 tests / 216 assertions pass using `SE_BROWSER_VERSION=157`. The installed Chrome 158 rejects Capybara 3.40.0's wildcard-origin session-reset call; [upstream issue #2865](https://github.com/teamcapybara/capybara/issues/2865) and [pending fix #2868](https://github.com/teamcapybara/capybara/pull/2868) describe the same failure. No application monkey patch or gem downgrade was introduced.
- RuboCop: 433 files, no offenses. Brakeman: no errors/warnings. Fresh RubySec and importmap audits are clear; importmap reports no outdated packages. Seed replant and production asset compilation pass; both Compose configurations validate.
- Independent review found no correctness/security findings and verified changed gem checksums, retained platforms, scanner digests, the immutable setup-ruby action commit and Buildx release-index availability.
- Gitea's first run stalled before checkout because the runner could not connect to Ubuntu's HTTP archive endpoint. The equivalent HTTPS request succeeded; CI now normalizes Ubuntu archive/security sources to HTTPS before installing packages. No APT signature verification was disabled. Unused host build cache older than a week was reclaimed to leave space for the new image; containers, volumes and backups were preserved.
- Gitea CI run 64 passed for release source `79a03a736ace083e2a72a95db7a25bbb9a66931e`, including Rails tests and every source SBOM generation/upload. The runner recovered after a restart; the tag build had been started using the full local verification while remote reporting was stalled. Remote CI was green before deployment.
- Before release, production still reported vulnerable Ruby 4.0.9; a fresh full archive and its SHA-256 checksum validated. Remediation requires the release/deployment checks recorded in the status ledger after rollout.

### Release And Production Verification — 2026-11-19

- Released v0.9.38 from `79a03a736ace083e2a72a95db7a25bbb9a66931e`; annotated tag object `0f6d3cfcf8850606772fc18242020cef7e45aeec` matches on Gitea and GitHub. Gitea CI run 64 and GitHub release run 44481612436 passed.
- Verified the public changelog and all three release asset hashes. Both architecture manifests identify the intended source, application version and Ruby 4.0.10. Cosign keyless signature, GitHub provenance bound to the exact source/ref/workflow, and the exact published CycloneDX SBOM attestation verify for `sha256:ce7d2f978afd139575754759da93e5028914a4bc915e5ef9264684fe8bfce6d2`.
- Santiago's final application play passed `ok=110 changed=25 unreachable=0 failed=0 rescued=0`, using the existing coherent-backup/post-check policy. Both running services use the verified image and report Ruby 4.0.10, Rails 8.1.4.1, Puma 8.1.2, Thruster 0.1.28 and the refreshed WebSocket libraries. PostgreSQL reports 17.12; its running amd64 digest belongs to the approved multi-platform index.
- Migrations are current; all four current-container queue processes have fresh heartbeats. Public health is 200, private bean/brew routes redirect to authentication, restart counts are zero and startup logs have no error markers. The updater is running; proxy and application maintenance ownership is clear.
- Predeployment and postdeployment full archives and SHA-256 checksums validate (completed at 07:26:23 UTC and 08:18:12 UTC). Private backup metadata and deployment evidence are retained outside Git on the controller.
- The first application play stopped before changing Roastnode because delegated proxy checks could not use the shared root-owned temporary directory. The documented interrupted-maintenance recovery passed with zero failed/unreachable/rescued counts. The final play used dedicated local and remote Ansible temp paths and passed every gate; no ownership token or gate check was bypassed.

## 2026-11-11 Dependency Refresh

- Updated CBOR 0.6.2.2, COSE 1.4.0, IRB 1.19.0, Minitest 6.1.0, net-ssh 7.3.10, Prism 2.1.0, RuboCop AST 1.51.0, Tailwind CSS 4.3.4 and WebAuthn 3.5.1 in the lockfile. The new WebAuthn and COSE releases admit CBOR 0.6; the full resolution also picked up the compatible Prism update.
- Updated RubyGems/Bundler to 4.0.24 and Node LTS to 26.13.1. Ruby 4.0.9, PostgreSQL 17.11, the vendored JavaScript and Cosign 3.1.4 remain current on their configured lines.
- Updated the pinned setup-ruby, Docker Login and Cosign Installer actions, plus cdxgen 13.7.0, Waybill 0.14.1, Syft 1.57.1 and BuildKit 0.35.0. Buildx stays on 0.38.2 until [Docker's setup action release index](https://github.com/docker/actions-toolkit/blob/main/.github/buildx-releases.json) includes the published 0.39.0 release; the tag build failed before bootstrapping the builder. Verified the cdxgen and Waybill SHA-256 pins against their published checksum files and the BuildKit index against Docker Hub and Google's public cache. Context7 was unavailable; package and tool metadata came from the official registries and upstream releases.

## 2026-11-04 Rails Security Refresh

- Updated Rails, Action Cable, Action Mailbox, Action Mailer, Action Pack, Action Text, Action View, Active Job, Active Model, Active Record, Active Storage, Active Support and Railties from 8.1.4 to 8.1.4.1. The official release addresses 21 security issues, including Active Storage external-tool processing, Strong Parameters, forwarded-IP handling, XSS, regular-expression/streaming denial of service, sessions, content negotiation, GCS direct uploads and Mailgun ingress.
- Gemfile retains `~> 8.1.4` and adds `>= 8.1.4.1`, preventing a downgrade below the security release while admitting later compatible 8.1 patches. Action View now requires rails-html-sanitizer >= 1.7.2; the existing 1.7.2 / Loofah 2.25.3 / Nokogiri 1.19.7 stack already satisfies the new minimums.
- Verified all 13 updated gem SHA-256 values against the Rails announcement, RubyGems version API, downloaded gem artifacts and lockfile. All 167 platform-specific specs retain checksum coverage; 134 unique gem names and all 10 platforms remain present. No unrelated gem version changed during `bundle update --all`.
- Compatibility: `strip_tags` now encodes quotation marks, invalid filename metadata is handled without a data migration, and unsafe SafeBuffer values serialized through Active Support MessagePack use a new marker that older Rails cannot read. Replace web and jobs together rather than keeping old workers beside the new release. The framework's ImageMagick policy requires mini_magick >= 5.1 only when that processor is selected; Roastnode's declared processor remains libvips.
- Rechecked every configured action against its official immutable release commit, plus RubyGems/Bundler, cdxgen, Waybill, Syft, Cosign, BuildKit and Buildx against official latest stable releases. All remain current at the versions recorded in the 2026-11-03 refresh; workflow pins and scanner checksums are unchanged. Ruby 4.0.9, Node 26.13.0 LTS, supported PostgreSQL 17.11 and vendored JavaScript also remain current. PostgreSQL major migration and the upstream-constrained gems/helper remain separate as documented below.
- Context7 remains unavailable; compatibility review used official Rails release notes, RubyGems/npm metadata and upstream release APIs. No application code or database schema was changed by this dependency refresh.

### Verification — 2026-11-04 Dependency Checkpoint

- Ruby 4.0.9 / Bundler 4.0.23: installation, `bundle check` and `bundle outdated --strict` pass. The unconstrained check lists only BinData, Marcel, net-ssh and Prism newer versions already blocked by parents.
- Fresh `bin/bundler-audit check --update` reports zero matches against 1,329 advisories at `adeaf1283ee64aae48bb61150a773283ff285175`, last updated 2026-11-03. It also reported zero matches before this Rails update: the database has not yet ingested today's Rails advisories. The official security release and four-way checksum verification establish the upgrade; a clean stale advisory index alone does not establish safety.
- Importmap vulnerability/currentness checks pass. Release/dependency configuration checks pass: 5 tests, 77 assertions, zero failures/errors/skips. The new regression proved that cached base stages could skip package upgrades; release builds now set `no-cache-filters: base` alongside `pull: true`. The pinned build action supports this input.
- Integrated local validation on Rails 8.1.4.1: 1,578 Rails tests / 15,583 assertions, 54 JavaScript tests and 16 browser tests / 216 assertions pass. Ruby lint (432 files), Brakeman, seed replant and production asset compilation pass. The final release-configuration delta also passed independent review and its focused tests.
- Published and deployed v0.9.35 from `033f508ee3057d648fe2df0f2b33d94d91d9dcd2`. Gitea CI and the GitHub release workflow passed; matching tags, release assets, both image architectures, Cosign signature, source-bound provenance and the exact published SBOM attestation verified. Santiago's Roastnode-only Ansible play completed with zero failed/unreachable/rescued counts. Both running services use the verified digest and patched framework; runtime protections, health, migrations, queue heartbeats and fresh before/after full backup checks passed. See the [release verification ledger](../docs/status.md#rails-security-release-verification--2026-11-04).

Official sources: [Rails announcement and gem checksums](https://rubyonrails.org/2026/11/4/Rails-8.0.5.2-and-8.1.4.1-have-been-released), [Rails 8.1.4.1 release notes](https://github.com/rails/rails/releases/tag/v8.1.4.1), [RubyGems Rails metadata](https://rubygems.org/api/v2/rubygems/rails/versions/8.1.4.1.json), [Ruby downloads](https://www.ruby-lang.org/en/downloads/), [Node downloads](https://nodejs.org/en/download), [PostgreSQL versioning](https://www.postgresql.org/support/versioning/).

## 2026-11-03 Security Refresh

Ruby 4.0.9 remains the latest stable Ruby and is already pinned in this checkout.
The previously deployed Ruby 4.0.7 does not include the integer-overflow fix
underlying GitLab's CVE-2026-97229, first shipped in Ruby 4.0.8. Ruby 4.0.9 also
includes the fix underlying CVE-2026-110264 and all related fixes listed in the
[Ruby advisory](https://www.ruby-lang.org/en/news/2026/10/23/regexp-fixes-for-gitlab-cves/).
The runtime fix takes effect only after rebuilding and redeploying the application
image; changing the repository's version pin alone does not update production.

Refreshed every compatible stable gem without changing Gemfile requirements:

| Package | Previous | Updated |
| --- | --- | --- |
| Addressable | 2.9.0 | 2.9.2 |
| Loofah | 2.25.2 | 2.25.3 |
| Msgpack | 1.8.6 | 1.8.7 |
| net-scp | 4.1.3 | 4.2.1 |
| net-sftp | 4.1.0 | 4.1.1 |
| Nokogiri | 1.19.4 | 1.19.7 |
| Rack | 3.2.7 | 3.2.8 |
| rails-html-sanitizer | 1.7.1 | 1.7.2 |
| RuboCop | 1.92.1 | 1.92.2 |
| Selenium WebDriver | 4.51.0 | 4.52.0 |
| Solid Queue | 1.7.0 | 1.7.2 |

- The before-refresh lockfile matched 22 distinct RubySec advisories across Addressable (7), Loofah (6), Nokogiri (3), Rack (4), and rails-html-sanitizer (2). Platform variants repeat Nokogiri findings in the raw scan. This includes Rack's high-severity multipart memory-exhaustion issue and sanitizer/XSS, URI-normalization, regular-expression denial-of-service, and Nokogiri memory-safety fixes. The refreshed graph matches no advisories; none were ignored.
- Solid Queue 1.7.2 fixes semaphore ownership when concurrency-limited jobs expire or their class disappears. Its upgrade guide explicitly requires no migration for this patch; optional 1.7 batch tables remain unused. Selenium 4.52.0 tightens HTTPS Grid certificate verification; local browser tests use the existing local driver configuration.
- Updated immutable ruby/setup-ruby 1.335.0 → 1.336.0, cdxgen 13.5.0 → 13.6.0, Waybill 0.13.0 → 0.14.0, Syft 1.55.0 → 1.56.0, BuildKit 0.34.1 → 0.34.2 and Buildx 0.38.1 → 0.38.2. BuildKit/Buildx releases include security fixes; Syft updates its vulnerable go-jose dependency. All other action commits match their official latest stable releases.
- Verified scanner Linux SHA-256 pins against official GitHub release asset digests and published checksum files. Downloaded macOS scanner artifacts also match both sources before execution.
- Verified BuildKit's new cache index `sha256:c5f8862f52499773af85bc07695b2379ef08e8002352b0df2c4864c91d78dabe` against Docker Hub and Google's public cache, including all AMD64/ARM64 configs and layers. Verified the current Ruby 4.0.9-slim index `sha256:575fcf0c168d396a6fa9fba87ea1e390ceb4904af6c3fe2bbfdf4824224628c3` and unchanged QEMU index/layers on both architectures too.
- Release builds now explicitly pull current base images. The Docker base stage applies available Debian package upgrades within the existing distribution release before installing runtime packages; there is no distribution or PostgreSQL major migration.
- Ruby 4.0.9, RubyGems/Bundler 4.0.23, Rails 8.1.4, Node 26.13.0 LTS, PostgreSQL 17.11, Cosign 3.1.4, Chart.js 4.6.1, Turbo 8.0.23 and Stimulus 3.2.2 remain current. PostgreSQL 18.6 still requires an explicit cluster migration and remains separate work.
- Context7 is unavailable in this session; compatibility checks used official release notes, RubyGems/npm registries and upstream APIs. No application behavior or database schema was changed by this dependency refresh.

Official sources: [Ruby downloads](https://www.ruby-lang.org/en/downloads/), [Node downloads](https://nodejs.org/en/download), [PostgreSQL versioning](https://www.postgresql.org/support/versioning/), [Rack 3.2.8 changelog](https://github.com/rack/rack/blob/v3.2.8/CHANGELOG.md), [Nokogiri 1.19.7](https://github.com/sparklemotion/nokogiri/releases/tag/v1.19.7), [Loofah 2.25.3](https://github.com/flavorjones/loofah/releases/tag/v2.25.3), [rails-html-sanitizer 1.7.2](https://github.com/rails/rails-html-sanitizer/releases/tag/v1.7.2), [Solid Queue upgrade guide](https://github.com/rails/solid_queue/blob/v1.7.2/UPGRADING.md), [setup-ruby 1.336.0](https://github.com/ruby/setup-ruby/releases/tag/v1.336.0), [cdxgen 13.6.0](https://github.com/cdxgen/cdxgen/releases/tag/v13.6.0), [Waybill 0.14.0](https://github.com/kusari-oss/waybill/releases/tag/v0.14.0), [Syft 1.56.0](https://github.com/anchore/syft/releases/tag/v1.56.0), [BuildKit 0.34.2](https://github.com/moby/buildkit/releases/tag/v0.34.2), [Buildx 0.38.2](https://github.com/docker/buildx/releases/tag/v0.38.2), [Docker image rebuild guidance](https://docs.docker.com/build/building/best-practices/#rebuild-your-images-often).

### Verification — 2026-11-03 Dependency Checkpoint

- Ruby 4.0.9 / Bundler 4.0.23: bundle installation/check and strict currentness pass. All 167 platform-specific locked specs retain checksum coverage; all 134 unique gem names and 10 lockfile platforms remain present.
- Fresh RubySec: 1,329 advisories, zero matches. Importmap vulnerability/currentness checks pass. Explicit npm bulk audit of Chart.js 4.6.1, embedded @kurkle/color 0.3.2, Turbo 8.0.23 and Stimulus 3.2.2 also returns no advisories.
- Brakeman 8.1.0 on Rails 8.1.4: zero errors and zero security warnings. Release/dependency configuration tests: 5 tests, 75 assertions, no failures/errors/skips. `git diff --check` passes.
- Checksum-verified macOS cdxgen/Waybill binaries scan a temporary fixture containing only Gemfile, Gemfile.lock and .ruby-version. cdxgen emits valid CycloneDX 1.6 with 170 components, including the Ruby runtime; Waybill emits CycloneDX 1.6 with 168 components and a nonempty SPDX 3 graph (1,276 nodes). Fixture-only missing identity/unlocked tzinfo-data warnings are expected. No private source or runtime data was uploaded.
- Full Rails/browser suites, the production image build and deployment verification belong to the integrated release checks and are not claimed by this checkpoint.

## 2026-10-28 Dependency Refresh

Refreshed the entire compatible gem graph from official RubyGems metadata, including every package in the latest Dependabot email list:

| Package | Previous | Updated |
| --- | --- | --- |
| WebAuthn | 3.4.3 | 3.5.0 |
| parser | 3.3.12.0 | 3.3.13.0 |
| Crass | 1.0.7 | 1.0.8 |
| net-sftp | 4.0.0 | 4.1.0 |
| net-scp | 4.1.0 | 4.1.3 |
| net-ssh | 7.3.6 | 7.3.8 |
| Bootsnap | 1.26.0 | 1.26.1 |
| CSV | 3.3.6 | 3.3.7 |
| io-console | 0.9.4 | 0.9.5 |
| Msgpack | 1.8.5 | 1.8.6 |
| Rack Test | 2.2.0 | 2.3.0 |
| RuboCop | 1.92.0 | 1.92.1 |
| tailwindcss-rails | 4.6.0 | 4.7.0 |

- Crass fixes CSS sanitizer tokenization (GHSA-pq4g-8rxf-4g29); net-scp/net-sftp harden server-controlled download paths and transfer handling; net-ssh 7.3.8 includes the ProxyJump security fix (GHSA-g2r2-x3p2-5677); Msgpack fixes recursive-unpacker memory safety and excessive allocation.
- WebAuthn 3.5 removes TokenBinding APIs that Roastnode does not use, strengthens backup-flag and credential-ID verification, and changes its default ceremony timeout to five minutes. Roastnode's challenge/session expiry and required user-verification settings remain in place.
- Ruby 4.0.7 → 4.0.9 and Node 26.12.0 → 26.13.0 LTS. Ruby version, Docker, CI and setup/production docs agree. RubyGems/Bundler 4.0.23 remains current. Built Ruby locally using the documented macOS configure workaround and verified Node against its published SHA-256 checksum.
- Vendored Chart.js 4.5.1 → 4.6.1, with matching importmap version, asset assertion and license attribution. Its bytes match the SHA-512-verified official npm tarball. Bundled @kurkle/color 0.3.2 and Hotwire Turbo/Stimulus are already current.
- Updated immutable action pins: ruby/setup-ruby 1.331.0 → 1.335.0 and docker/login-action 4.6.0 → 4.7.0. Checked every other configured action against its official latest stable release.
- Updated cdxgen 13.4.0 → 13.5.0 and Waybill 0.11.0 → 0.13.0. Linux CI and local macOS binaries match official GitHub asset digests and published checksum files. Both emit CycloneDX 1.6 with 168 components from a manifest-only fixture; Waybill also emits a nonempty SPDX 3 graph. No private source or runtime data was uploaded during these local checks.
- Updated BuildKit 0.34.0 → 0.34.1 and Buildx 0.38.0 → 0.38.1. The new BuildKit public-cache digest and Ruby 4.0.9-slim both expose AMD64/ARM64 manifests with available configs/layers. Cosign 3.1.4 and Syft 1.55.0 remain current.
- Strict Bundler currentness passes. Newer net-ssh 8.0.4 is blocked by Kamal 2.12.0's `~> 7.3`; Prism 2.1.0 is blocked by Minitest 6.0.6's `~> 1.5` and RuboCop AST 1.50.0's `~> 1.7`. BinData and Marcel remain constrained as documented below. No constraints were bypassed or advisories ignored.
- PostgreSQL remains at supported 17.11; upgrading its major requires a separate explicit cluster/data-volume migration.
- Context7 was unavailable; compatibility review used official package registries, release notes and GitHub APIs. No application behavior or database schema was changed.

Official sources: [WebAuthn 3.5](https://github.com/cedarcode/webauthn-ruby/releases/tag/v3.5.0), [Crass 1.0.8](https://github.com/rgrove/crass/blob/v1.0.8/HISTORY.md), [net-scp changelog](https://github.com/net-ssh/net-scp/blob/master/CHANGES.txt), [net-sftp changelog](https://github.com/net-ssh/net-sftp/blob/master/CHANGES.txt), [net-ssh 7.3.8](https://rubygems.org/gems/net-ssh/versions/7.3.8), [Ruby 4.0.9](https://github.com/ruby/ruby/releases/tag/v4.0.9), [Node 26.13.0](https://github.com/nodejs/node/releases/tag/v26.13.0), [Chart.js 4.6.1](https://github.com/chartjs/Chart.js/releases/tag/v4.6.1), [cdxgen 13.5](https://github.com/cdxgen/cdxgen/releases/tag/v13.5.0), [Waybill 0.13](https://github.com/kusari-oss/waybill/releases/tag/v0.13.0).

### Verification — 2026-10-28

- Ruby 4.0.9 with RubyGems/Bundler 4.0.23: bundle installation/check, native pg/CBOR/libvips loading and full Rails suite passed: 1,574 tests, 15,538 assertions, zero failures/errors/skips. The preliminary run overlapped another test process and encountered two database deadlocks; both processes finished/stopped before the isolated successful full run.
- Browser suite: 15 tests, 206 assertions, zero failures/errors/skips. Node 26.13.0 JavaScript suite: 52 passed, zero failed.
- RuboCop inspected 432 files with no offenses. Release/dependency configuration: 5 tests, 75 assertions, zero failures/errors. Brakeman 8.1.0: zero errors/warnings. Fresh RubySec and importmap audits report no known vulnerabilities; importmap currentness passes.
- Production `assets:precompile` passed using a dummy build secret and build-only WebAuthn origin; generated production assets were removed after validation. Both development/production Compose configuration checks passed.
- Independent read-only review verified official checksums for all 13 changed gems, unchanged lockfile platform/checksum coverage, action release commits, scanner digests, Chart.js npm integrity/license and the BuildKit cache index. No actionable issues were found.
- Local Docker API inspection timed out, so no local Docker image build is claimed. Official Ruby/BuildKit image availability was verified for both architectures; release image build verification remains part of release publishing.

## 2026-10-20 Runtime and Tool Refresh

- Upgraded Ruby 3.3.12 → 4.0.7, the newest stable release. `.ruby-version`, Docker, CI and setup/production documentation agree. Docker and CI explicitly install RubyGems/Bundler 4.0.23 instead of retaining the older runtime default.
- Updated CI JavaScript tests to Node.js 26.12.0, the newest stable Current release. Node is used for development/tests; production assets continue to use importmaps and the Rails Tailwind gem.
- Updated immutable ruby/setup-ruby 1.329.0 → 1.331.0. Every other configured action was compared with its official newest release and already matched its immutable release commit.
- Updated Waybill 0.10.0 → 0.11.0, verifying the Linux checksum against both GitHub release metadata and the published SHA256SUMS file. cdxgen 13.4.0 is already current.
- Updated the digest-pinned BuildKit bootstrap image 0.33.1 → 0.34.0 and explicitly selected Buildx 0.38.0. Verified both Linux architecture manifests, configs and all layers for BuildKit, the unchanged current QEMU image, and Ruby 4.0.7-slim at the public cache.
- Explicitly selected Cosign 3.1.4 and Syft 1.55.0. The latest installer/SBOM actions otherwise default to older Cosign 3.0.6 and Syft 1.54.0.
- Compared all 134 locked gem names plus Bundler with official RubyGems stable metadata and ran `bundle update --all` on Ruby 4.0.7. The lockfile is unchanged: all compatible gems are already current. Strict currentness passes; only upstream-constrained BinData 3.0.1 and Marcel 2.1.0 remain unavailable. WebAuthn 3.4.3 and tpm-key_attestation 0.14.2 require `bindata ~> 2.4`; Active Storage 8.1.4 requires `marcel ~> 1.0`.
- Chart.js 4.5.1, Turbo 8.0.23 and Stimulus 3.2.2 match newest npm metadata and their existing vendored/gem assets. Both importmap audits pass.
- PostgreSQL 17.11 remains the newest patch on the existing major. PostgreSQL 18.6 requires a separate explicit cluster/data-volume migration; no existing volume was migrated. Prerelease Ruby 4.1/PostgreSQL 19 versions are excluded.
- Context7 was unavailable; review used official release notes, RubyGems/npm registries and GitHub release APIs. The local Ruby build reproduced upstream macOS 26/SDK 27 issue [#22311](https://bugs.ruby-lang.org/issues/22311); the documented configure workaround produced a working 4.0.7 installation without an application patch.

### Verification — 2026-10-20

- Ruby 4.0.7 with RubyGems/Bundler 4.0.23: `bundle check`, `bundle update --all`, strict currentness, Rails 8.1.4 application boot and native CBOR/libvips/pg loading passed.
- Fresh RubySec audit: 1,266 advisories, 0 vulnerabilities. Importmap reports no outdated or vulnerable packages. Brakeman 8.1.0 on Ruby 4.0.7 reports 0 errors and 0 security warnings.
- Release/dependency configuration tests: 5 tests, 75 assertions, 0 failures/errors. Node 26.12.0 controller tests: 36 passed, 0 failed at this dependency checkpoint; integration adds further feature tests separately.
- Checksum-verified Waybill 0.11.0 macOS binary emitted CycloneDX 1.6 with 168 components and a nonempty SPDX 3 graph from a manifest-only fixture. No source or runtime data was uploaded.
- A full updated-stack Rails/browser suite and production asset/image verification are part of the parallel-coffee integration/release checks. Local Docker CLI inspection did not respond, so this dependency checkpoint does not claim a local production image build.

Official sources: [Ruby 4.0.7](https://www.ruby-lang.org/en/news/2026/09/15/ruby-4-0-7-released/), [Ruby 4 release notes](https://www.ruby-lang.org/en/news/2025/12/25/ruby-4-0-0-released/), [RubyGems/Bundler 4.0.23](https://github.com/rubygems/rubygems/releases/tag/v4.0.23), [Node 26.12.0](https://github.com/nodejs/node/releases/tag/v26.12.0), [ruby/setup-ruby 1.331.0](https://github.com/ruby/setup-ruby/releases/tag/v1.331.0), [Waybill 0.11.0](https://github.com/kusari-oss/waybill/releases/tag/v0.11.0), [BuildKit 0.34.0](https://github.com/moby/buildkit/releases/tag/v0.34.0), [Buildx 0.38.0](https://github.com/docker/buildx/releases/tag/v0.38.0), [Cosign 3.1.4](https://github.com/sigstore/cosign/releases/tag/v3.1.4), [Syft 1.55.0](https://github.com/anchore/syft/releases/tag/v1.55.0), and [PostgreSQL 17.11](https://www.postgresql.org/docs/release/17.11/).

## 2026-10-15 Compatible Refresh

Updated every gem that Bundler can resolve within the app's current dependency
constraints, including all six packages from the Dependabot email list:

| Package | Previous | Updated |
| --- | --- | --- |
| date | 3.5.1 | 3.6.0 |
| JSON | 3.0.2 | 3.1.0 |
| net-imap | 0.6.7 | 0.6.8 |
| net-ssh | 7.3.3 | 7.3.6 |
| prettyprint | 0.2.0 | 0.2.1 |
| RuboCop | 1.91.0 | 1.92.0 |
| Selenium WebDriver | 4.50.0 | 4.51.0 |
| Thruster | 0.1.26 | 0.1.27 |
| URI | 1.1.1 | 1.1.2 |
| Bundler | 4.0.22 | 4.0.23 |

- Preserved all locked platforms and checksum coverage, including every Thruster platform variant. No Gemfile constraint changes or application patches were needed.
- Updated immutable CI action pins for ruby/setup-ruby 1.329.0 and actions/setup-node 7.1.0. Checked every other configured action against its latest official release; all were already current.
- Updated cdxgen 13.3.0 → 13.4.0 and Waybill 0.9.0 → 0.10.0. Verified the pinned Linux SHA-256 values against both GitHub release metadata and upstream checksum files. Existing CycloneDX 1.6 and offline/no-install invocation settings are preserved.
- Rails 8.1.4 and vendored Chart.js 4.5.1 were already current. Ruby 3.3.12 and PostgreSQL 17.11 remain the latest patches on the selected runtime lines. Ruby 4/PostgreSQL 18 migrations remain separate work; no database-volume migration was performed.
- `bundle outdated --strict` reports `Bundle up to date!`. The unrestricted check lists only bindata 3.0.1 and Marcel 2.1.0, blocked by upstream constraints documented below.
- Context7 was unavailable; compatibility review used official package release notes and registry metadata. JSON 3.1 tightens generation of non-ASCII binary strings, so existing export/backup/import tests are included in the full Rails verification.

Official sources: [URI 1.1.2](https://github.com/ruby/uri/releases/tag/v1.1.2), [Date 3.6.0](https://github.com/ruby/date/releases/tag/v3.6.0), [Selenium changelog](https://github.com/SeleniumHQ/selenium/blob/trunk/rb/CHANGES), [RuboCop changelog](https://github.com/rubocop/rubocop/blob/master/CHANGELOG.md), [Thruster 0.1.27](https://github.com/basecamp/thruster/releases/tag/v0.1.27), [JSON changelog](https://github.com/ruby/json/blob/master/CHANGES.md), [Bundler 4.0.23](https://rubygems.org/gems/bundler/versions/4.0.23), [ruby/setup-ruby 1.329.0](https://github.com/ruby/setup-ruby/releases/tag/v1.329.0), [setup-node 7.1.0](https://github.com/actions/setup-node/releases/tag/v7.1.0), [cdxgen 13.4.0](https://github.com/cdxgen/cdxgen/releases/tag/v13.4.0), and [Waybill 0.10.0](https://github.com/kusari-oss/waybill/releases/tag/v0.10.0).

## Verification — 2026-10-15

- Full Rails suite: 1,513 tests, 15,211 assertions, no failures, errors, or skips (`POSTGRES_PORT=55433 PARALLEL_WORKERS=1`). Includes export, backup/restore, media, authentication, and workspace-isolation coverage.
- Browser suite on Selenium 4.51.0: 9 tests, 136 assertions, no failures, errors, or skips.
- JavaScript controller tests: 31 passed. RuboCop 1.92.0: 412 files, no offenses. Release/dependency configuration checks: 5 tests, 75 assertions, no failures or errors.
- Fresh RubySec and importmap audits passed; Brakeman 8.1.0 reported 0 errors and 0 security warnings. Both importmap currentness and strict Bundler currentness checks passed.
- Production `assets:precompile` passed using a dummy build secret and build-only WebAuthn origin; generated production assets were cleaned afterward. The test-only `db:seed:replant` CI check passed.
- Checksum-verified macOS builds of cdxgen 13.4.0 and Waybill 0.10.0 generated CycloneDX 1.6 with 168 components each from a temporary fixture containing only Gemfile and Gemfile.lock. Waybill also produced a nonempty SPDX 3 graph. No source or runtime data was uploaded. Linux CI asset hashes were independently cross-checked against upstream checksum files.
- Independent read-only review found no actionable issues and confirmed Ruby compatibility, preserved platform locks, local gem artifact checksums, immutable action pins, and scanner asset digests.
- Restarted `bin/dev` in the `roastnode-dev` tmux session with the updated bundle; `/up` returned HTTP 200 through localhost and the configured LAN DNS hostname on port 3001, listening on all interfaces.
- Production Docker image builds and remote GitHub/Gitea workflow execution were not verified for this refresh. No remote Dependabot PR or alert state was changed.

## 2026-10-03 Compatible Refresh

- Updated Rails and its framework gems from 8.1.3.1 to 8.1.4. This release fixes JSON 3 decoding, allowing removal of the temporary direct JSON constraint and updating JSON 2.21.2 to 3.0.2. No framework monkey patch was added.
- Updated the remaining compatible gem graph, including pg 1.7.0, image_processing 2.2.0, RubyZip 3.7.0, Solid Cable 4.1.0, Selenium WebDriver 4.50.0, Brakeman 8.1.0, and RuboCop Rails 2.38.0, together with transitive dependencies.
- Updated Bundler 4.0.21 to 4.0.22. All locked platforms and gem checksums remain covered.
- Updated immutable workflow pins for ruby/setup-ruby 1.327.0 and anchore/sbom-action 0.24.3. The remaining workflow actions were checked against their official releases and were already current.
- Updated downloaded CI scanners to cdxgen 13.3.0 and Waybill 0.9.0, with verified official Linux release SHA-256 digests. CycloneDX 1.6 and offline/no-install settings remain configured. cdxgen's release includes security hardening of wrapper execution, path handling, and credential forwarding.
- Ruby 3.3.12 and PostgreSQL 17.11 remain current patches on the configured release lines. Ruby 4 and PostgreSQL 18 major migrations remain separate work; the database volume was not migrated.
- Vendored Chart.js 4.5.1 remains current. Importmap reports no outdated packages.
- The latest Dependabot version-update PRs (#81–95) were already closed. GitHub's authenticated security-alert endpoint still returns HTTP 403, so remote security-alert counts and closure could not be verified. The local advisory scans establish the results above.

Official sources: [Rails 8.1.4](https://github.com/rails/rails/releases/tag/v8.1.4), [Bundler 4.0.22](https://rubygems.org/gems/bundler/versions/4.0.22), [Ruby releases](https://www.ruby-lang.org/en/downloads/), [PostgreSQL versioning](https://www.postgresql.org/support/versioning/), [ruby/setup-ruby 1.327.0](https://github.com/ruby/setup-ruby/releases/tag/v1.327.0), [SBOM action 0.24.3](https://github.com/anchore/sbom-action/releases/tag/v0.24.3), [cdxgen 13.3.0](https://github.com/cdxgen/cdxgen/releases/tag/v13.3.0), and [Waybill 0.9.0](https://github.com/kusari-oss/waybill/releases/tag/v0.9.0).

## Verification — 2026-10-03

- Final full Rails suite: 1,483 tests, 14,983 assertions, no failures, errors, or skips (`POSTGRES_PORT=55433 PARALLEL_WORKERS=1`).
- Updated-stack browser tests: 7 tests, 91 assertions, no failures or errors; covers new-bag first/second/third settings, browser Back, copying, draft recovery, and mobile light/dark layouts.
- JavaScript controller tests: 18 passed. RuboCop: 406 files, no offenses. Fresh RubySec, importmap, and Brakeman checks passed as described above.
- Production `assets:precompile` passed with a dummy build secret and build-only WebAuthn origin. Generated local production assets were cleaned afterward. The test-environment `db:seed:replant` CI check passed.
- Independent review confirmed action SHAs and scanner digests against official metadata, checksum coverage for all 167 platform-specific locked specs, and compatibility of Rails/pg with JSON 3. No new schema requirement was found.
- Verified macOS scanner binaries against official digests and generated SBOMs from a temporary fixture containing only the updated Gemfile and lockfile: cdxgen 13.3.0 and Waybill 0.9.0 each emitted CycloneDX 1.6 with 168 components; Waybill also emitted a nonempty SPDX 3 graph. The fixture's unlocked `tzinfo-data` declaration and absent repository identity produced expected Waybill warnings. No source or private runtime data was uploaded.
- `docker build --pull -t roastnode:dependency-refresh .` was attempted twice; both attempts timed out resolving `docker/dockerfile:1` from Docker Hub before the application build began. Production Docker image verification remains unavailable for this refresh; the local asset build passed.
- Remote GitHub/Gitea workflow execution and GitHub security-alert closure have not been verified.

## 2026-09-17 Compatible Refresh

The four emailed Dependabot items are version-update PRs, all already closed
without merging. Their titles alone do not establish security vulnerabilities.
The authenticated GitHub alerts endpoint still returns HTTP 403, so remote
security-alert counts and closure cannot be verified with the available token.

| Dependabot item | Result |
| --- | --- |
| [Msgpack #77](https://github.com/d33pjs/roastnode/pull/77) | Updated 1.8.4 → 1.8.5. |
| [JWT #78](https://github.com/d33pjs/roastnode/pull/78) | Updated 3.2.0 → 3.3.0. |
| [BigDecimal #79](https://github.com/d33pjs/roastnode/pull/79) | Updated 4.1.2 → 4.1.3. |
| [JSON #80](https://github.com/d33pjs/roastnode/pull/80) | Retained 2.21.2: JSON 3.0.2 still breaks Rails 8.1.3.1's JSON decoder. |

- Refreshed the complete gem graph, also updating Fugit 1.13.0 → 1.14.0, io-console 0.9.2 → 0.9.3, and net-protocol 0.3.0 → 0.4.0. All six updated gems are transitive dependencies.
- Updated Bundler 4.0.17 → stable 4.0.21, including its lockfile checksum. Bundler also added the checksum-protected generic FFI 1.17.4 variant while preserving the existing platform locks.
- Updated immutable workflow pins for ruby/setup-ruby 1.321.0 → 1.323.0, docker/setup-qemu-action 4.3.0 → 4.4.0, docker/setup-buildx-action 4.3.0 → 4.4.1, and docker/build-push-action 7.3.0 → 7.4.0. The build-push release includes a fix for workflow command injection in metadata logs.
- Checked every other workflow action and both downloaded CI scanners against their official latest releases; they were already current. Vendored Chart.js 4.5.1 is also current, and importmap reports no outdated packages.
- Rails 8.1.3.1 remains the latest stable release. Ruby 3.3.12 and PostgreSQL 17.11 remain current patches on the configured release lines; the previously deferred major migrations remain separate work.
- Reproduced the JSON incompatibility outside the application bundle with JSON 3.0.2 and Active Support 8.1.3.1: `ActiveSupport::JSON.decode('{"a":1}')` raises `ArgumentError: wrong number of arguments (given 2, expected 1)`. Retained the existing Gemfile constraint and added no advisory exclusions.
- `bundle outdated --strict` reports `Bundle up to date!`; the unconstrained check lists only bindata 3.0.0, JSON 3.0.2, and Marcel 2.1.0, with the existing compatibility constraints documented below.

Official sources: [Bundler 4.0.21](https://rubygems.org/gems/bundler/versions/4.0.21), [Ruby releases](https://www.ruby-lang.org/en/downloads/), [PostgreSQL versioning](https://www.postgresql.org/support/versioning/), [ruby/setup-ruby 1.323.0](https://github.com/ruby/setup-ruby/releases/tag/v1.323.0), [QEMU action 4.4.0](https://github.com/docker/setup-qemu-action/releases/tag/v4.4.0), [Buildx action 4.4.1](https://github.com/docker/setup-buildx-action/releases/tag/v4.4.1), and [build-push action 7.4.0](https://github.com/docker/build-push-action/releases/tag/v7.4.0).

## Verification — 2026-09-17

- `env POSTGRES_PORT=55433 PARALLEL_WORKERS=1 bin/rails test`: 1,450 tests and 14,865 assertions, no failures, errors, or skips. Uses Roastnode's PostgreSQL container and single-process execution for the existing macOS fork limitation.
- `node --test test/javascript/*.mjs`: all 7 JavaScript controller tests passed.
- `ruby test/services/release_version_configuration_test.rb`: 4 tests and 56 assertions passed, including immutable action pins and dependency inventory counts.
- `bundle --version` reports 4.0.21; `bundle check` passes; RuboCop inspected 402 files with no offenses.
- Fresh RubySec and importmap audits report no known vulnerabilities. Brakeman 8.0.6 reports 0 errors and 0 security warnings.
- JSON 3.0.2 compatibility probe fails as described above; the retained JSON 2.21.2 passes the full Rails suite.
- The CI seed check (`RAILS_ENV=test`, `POSTGRES_PORT=55433`, `bin/rails db:seed:replant`) passed. Independent review found no issues and rechecked all four action SHAs, the release configuration tests, and production schedule parsing with Fugit 1.14.0.
- `docker build --pull -t roastnode:dependency-refresh .` passed on Linux ARM64, including a fresh base-image pull, Bundler installation, native gems, Bootsnap, and production Tailwind/Propshaft asset compilation. Resulting image: `sha256:74abfa4e18228c786f916107fabb41e0415b2deaaece1f4361c1db3d4f79757d`. The build did not capture local Git provenance because the default Xcode Git shim requires license acceptance; this does not affect the image build checks.
- Remote GitHub/Gitea workflow execution and GitHub security-alert closure have not been verified.

## 2026-09-10 Compatible Refresh (Historical)

- Bootsnap 1.25.0 → 1.26.0; image_processing 2.0.3 → 2.1.0; RubyZip 3.5.0 → 3.6.0; Selenium WebDriver 4.47.0 → 4.49.0; Solid Queue 1.6.0 → 1.7.0; Thruster 0.1.25 → 0.1.26 across all locked platforms.
- Transitive gems: et-orbi 1.4.1 → 1.4.2; net-imap 0.6.6 → 0.6.7; net-protocol 0.2.2 → 0.3.0; parallel 2.1.0 → 2.2.0; RBS 4.1.3 → 4.2.0; RuboCop 1.89.0 → 1.91.0.
- JSON 3.0.2 was evaluated and fails `ActiveSupport::JSON.decode` on Rails 8.1.3.1 because it removes positional parser options. The Gemfile now declares `json >= 2.21.2, < 3`, resolving to the current compatible 2.21.2. No framework monkey patch or ignored advisory was added.
- Workflow actions: anchore/sbom-action 0.24.0 → 0.24.2 and docker/setup-qemu-action 4.2.0 → 4.3.0, both pinned to verified immutable commits. Other existing actions were already current. Node.js 24 LTS with SHA-pinned actions/setup-node 7.0.0 runs the new chart controller tests in Gitea CI; `bin/ci` runs those tests too.
- CI scanners: cdxgen 12.8.4 → 13.1.0 and Waybill 0.2.0 → 0.7.0, with updated release SHA-256 checksums. cdxgen explicitly generates CycloneDX 1.6 and disables dependency installation, preserving the existing ingestion format across its major upgrade. Waybill retains offline dual-format CycloneDX/SPDX generation.
- Rails 8.1.3.1, Bundler 4.0.17, and vendored Chart.js 4.5.1 were already current. Ruby 3.3.12 and PostgreSQL 17.11 remain current patches on the selected runtime branches; newer major migrations are listed below.
- GitHub's Dependabot alerts API returned a token-scope restriction, and the available browser is not signed in to GitHub. Therefore no claim is made about the remote alert count or closure. Fresh RubySec and npm audits verify the local dependency graph instead.

Official sources: [Ruby releases](https://www.ruby-lang.org/en/downloads/), [PostgreSQL releases](https://www.postgresql.org/docs/release/), [Chart.js releases](https://github.com/chartjs/Chart.js/releases), [cdxgen 13.1.0](https://github.com/cdxgen/cdxgen/releases/tag/v13.1.0), [Waybill 0.7.0](https://github.com/kusari-oss/waybill/releases/tag/v0.7.0), [SBOM action 0.24.2](https://github.com/anchore/sbom-action/releases/tag/v0.24.2), and [QEMU action 4.3.0](https://github.com/docker/setup-qemu-action/releases/tag/v4.3.0).

## Verification — 2026-09-10

- `env POSTGRES_PORT=55433 PARALLEL_WORKERS=1 bin/rails test`: 1,450 tests, 14,865 assertions, no failures, errors, or skips. Single-process execution avoids the existing native PostgreSQL adapter crash during macOS fork-based parallel runs. Two backup-restore assertions now use their fixture clock explicitly instead of the wall clock.
- `node --test test/javascript/*.mjs`: 7 chart configuration, lifecycle, tooltip, and fallback tests passed.
- `bin/rubocop`: 402 files inspected with RuboCop 1.91.0, no offenses.
- Fresh `bin/bundler-audit check --update` and `bin/importmap audit`: no known vulnerabilities. Brakeman: no errors or warnings.
- Production `assets:precompile` with a dummy secret and build-only WebAuthn origin: passed, including the new statistics controller. Generated assets were cleaned afterward.
- Verified official macOS scanner binaries against their release checksums and smoke-tested a temporary fixture containing only the committed dependency manifests. cdxgen 13.1.0 and Waybill 0.7.0 each emitted CycloneDX 1.6 with 168 components; Waybill also emitted a nonempty SPDX 3 graph. Linux CI execution and remote Dependabot alert closure have not been verified.
- Independent visual review passed at desktop, tablet, and mobile widths in light/dark modes, including chart rendering, long names, larger datasets, keyboard focus, and empty filters.

## 2026-08-20 Compatible Refresh (Historical)

The final `Gemfile.lock` diff updated these direct dependencies:

- Rails 8.1.3 to 8.1.3.1.
- Bootsnap 1.24.6 to 1.25.0.
- Brakeman 8.0.5 to 8.0.6.
- CSV 3.3.5 to 3.3.6.
- image_processing 2.0.2 to 2.0.3.
- RubyZip 3.4.1 to 3.5.0.
- Selenium WebDriver 4.46.0 to 4.47.0.
- Solid Queue 1.5.0 to 1.6.0.
- Thruster 0.1.23 to 0.1.25, including all locked native platforms.

It also updated these transitive dependencies:

- Action Cable, Action Mailbox, Action Mailer, Action Pack, Action Text, Action View, Active Job, Active Model, Active Record, Active Storage, Active Support, and Railties from 8.1.3 to 8.1.3.1.
- ERB 6.0.6 to 6.0.7; et-orbi 1.4.0 to 1.4.1; io-console 0.8.2 to 0.9.2; JSON 2.21.1 to 2.21.2; Msgpack 1.8.3 to 1.8.4; net-imap 0.6.4.1 to 0.6.6; and Rack 3.2.6 to 3.2.7.
- RBS 4.0.3 to 4.1.3; Reline 0.6.3 to 0.7.0; RuboCop 1.88.2 to 1.89.0; RuboCop Performance 1.26.1 to 1.27.0; and RuboCop Rails 2.36.0 to 2.37.0.
- SSHKit 1.25.0 to 1.25.1; TPM Key Attestation 0.14.1 to 0.14.2; and Zeitwerk 2.8.2 to 2.8.3.

The non-gem inventory refresh updated PostgreSQL 17.10 to 17.11, cdxgen
12.8.1 to 12.8.4, Waybill 0.1.0-alpha.67 to 0.2.0, and compatible
full-SHA-pinned workflow actions. Official current-release sources were checked
on 2026-08-20: Ruby 3.3.12, PostgreSQL 17.11, and Chart.js 4.5.1 are current for
their selected release lines.

## Remediated Findings

### DEP-001 — Vulnerable transitive Ruby packages

Severity before remediation: High.

The old lockfile matched 22 RubySec advisories across seven transitive packages:

- `concurrent-ruby`: CVE-2026-54904, CVE-2026-54905, and CVE-2026-54906.
- `crass`: GHSA-6jxj-px6v-747w, GHSA-6wmf-3r64-vcwv, GHSA-8vfg-2r28-hvhj, and GHSA-wwpr-jff3-395c.
- `json`: CVE-2026-54696.
- `loofah`: GHSA-5qhf-9phg-95m2, GHSA-8whx-365g-h9vv, and GHSA-9wjq-cp2p-hrgf.
- `nokogiri`: GHSA-5prr-v3j2-97mh, GHSA-5v8h-3h3q-446p, GHSA-8678-w3jw-xfc2, GHSA-9cv2-cfxc-v4v2, GHSA-g9g8-vgvw-g3vf, GHSA-p67v-3w7g-wjg7, GHSA-phwj-rprq-35pp, GHSA-wfpw-mmfh-qq69, and GHSA-wjv4-x9w8-wm3h.
- `rails-html-sanitizer`: GHSA-cj75-f6xr-r4g7.
- `websocket-driver`: CVE-2026-61666.

The distribution reported by the advisory metadata was 0 Critical, 1 High, 2 Medium, 2 Low, and 17 without a severity rating. Updating the dependency graph moved all affected packages to fixed versions. A fresh RubySec database scan now reports no vulnerabilities.

### DEP-002 — Runtime and Ruby toolchain patches

Severity before remediation: Medium.

- Ruby was updated from 3.3.11 to the supported security patch 3.3.12.
- Bundler was updated from 4.0.9 to 4.0.17.
- Compatible direct and transitive gems were updated, including Kamal, Selenium, Solid Cable, Solid Queue, Tailwind CSS, Thruster, RuboCop, Nokogiri, JSON, and Rails HTML Sanitizer.

That historical refresh used Rails 8.1.3.1; the current refresh uses 8.1.4.1.

### DEP-003 — Image processing major upgrade

Severity before remediation: Low.

`image_processing` was intentionally upgraded from 1.14.0 to 2.0.2. `ruby-vips` is now an explicit direct dependency at 2.3.0 so the production image processor is declared instead of arriving only transitively. A regression test processes a real image and verifies the transformed dimensions and bytes instead of accepting the controller's fallback-to-original path.

### DEP-004 — Dependabot upgrades skipped after closed pull requests

Severity before remediation: Low.

The Dependabot Actions run succeeded, but it skipped six GitHub Actions updates because matching pull requests had previously been closed without merging. The workflows were updated manually:

- `actions/checkout` 6 to 7.
- `docker/setup-qemu-action` 3 to 4.
- `docker/setup-buildx-action` 3 to 4.
- `docker/login-action` 3 to 4.
- `docker/build-push-action` 6 to 7.
- `sigstore/cosign-installer` 4.1.0 to 4.1.2.

Dependabot is also configured to consider indirect dependencies explicitly.

### DEP-005 — Mutable and obsolete CI tool downloads

Severity before remediation: Medium.

The Gitea workflow downloaded release binaries without verifying their contents, and its `mikebom` source had been renamed upstream. The workflow now pins both the version and SHA-256 checksum for:

- cdxgen 12.8.4.
- Waybill 0.2.0.

The existing `MIKEBOM` environment-variable names remain as compatibility aliases for existing deployment configuration, but the installed and invoked tool is Waybill. The Gitea PostgreSQL service image was also updated from 17.5 to the current 17.11 patch.

All third-party workflow actions are pinned to reviewed full commit SHAs, with their release versions retained as comments so Dependabot can continue proposing updates. Downloaded scanner archives and extraction directories are staged outside the source tree so they do not contaminate the generated source SBOM.

## Residual and Deferred Items

### `bindata` 3.x

`bundle outdated` without strict compatibility filtering reports `bindata` 3.0.1, but WebAuthn 3.5.2 and TPM Key Attestation 0.14.3 both require `bindata ~> 2.4`. Version 2.5.1 has no matching RubySec advisory, so this is accepted until both parents widen their constraints.

### JSON 3.x — resolved on 2026-10-03

Rails 8.1.4 fixes JSON 3 decoding. The temporary JSON constraint was removed. The 2026-10-15 refresh now uses JSON 3.1.0.

### Marcel 2.x

Marcel 2.1.0 is available, but Active Storage 8.1.4.1 requires `marcel ~> 1.0`. The lockfile retains the latest compatible 1.2.1, which has no matching advisory in the refreshed RubySec database.

### net-ssh 8.x and Prism 2.x — resolved

Kamal 2.13.0 allows net-ssh 8.x. The lockfile now uses net-ssh 8.3.0 and Prism 2.3.0.

### Chart.js's bundled color helper

The official Chart.js 4.6.4 browser distribution embeds `@kurkle/color` 0.6.6, as
recorded in its bundle. The vendored browser file matches the
SHA-512-verified npm distribution.

### Ruby and PostgreSQL defaults

Ruby 4.0.10 is now installed and verified with the full Rails/browser suites, native extensions and production asset compilation. The runtime requirement, Docker and CI agree. The repository's default PostgreSQL image uses 17.12. Self-hosters upgrading an existing data volume to a newer major must migrate their data.

## Supply-Chain and License Review

- The Gemfile and lockfile use a single RubyGems source.
- The lockfile contains checksums for all locked gems.
- No likely typo-squatted or dependency-confusion package names were identified.
- All reviewed Ruby packages declare a license. Brakeman's custom public-use license is retained as an informational note; no new license conflict was introduced.
- Chart.js 4.6.4 includes `@kurkle/color` 0.6.6, with both MIT license notices in the vendored JavaScript directory.
- Elms Sans remains pinned to the selected upstream source revision.

## Historical Verification — 2026-08-20

The final compatibility run on 2026-08-20 used these commands:

```text
/usr/bin/time -p bundle check
# PASS: Gemfile dependencies satisfied.

/usr/bin/time -p env RUBOCOP_CACHE_ROOT=tmp/rubocop bin/rubocop
# PASS: 333 files inspected, no offenses.

/usr/bin/time -p env POSTGRES_PORT=55433 PARALLEL_WORKERS=1 bin/rails test
# PASS: 1,004 runs, 8,318 assertions, 0 failures, 0 errors, 0 skips.

/usr/bin/time -p ruby test/services/release_version_configuration_test.rb
# PASS on the final reviewed head: 4 runs, 54 assertions, 0 failures, 0 errors, 0 skips.

/usr/bin/time -p env PATH=/Users/d33pjs/.rbenv/versions/3.3.12/bin:/usr/local/bin:/usr/bin:/bin RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 ROASTNODE_WEBAUTHN_ORIGIN=https://build.roastnode.invalid bin/rails assets:precompile
# PASS on the final reviewed head: Ruby 3.3.12, Tailwind CSS 4.3.3, and Propshaft completed successfully.

/usr/bin/time -p docker build -t roastnode:dependency-refresh .
# PASS: linux/arm64 image sha256:adc7087d16a219f4c08a9aa4e557778a9900bd6c762a9b70be3d3ec6c69f0f3a, 695,866,433 bytes.

/usr/bin/time -p docker compose -f compose.yaml config --quiet
# PASS: development Compose configuration valid.

/usr/bin/time -p env ROASTNODE_ENV_FILE=production.env.example docker compose --env-file deploy/production.env.example -f deploy/compose.production.yml config --quiet
# PASS: production Compose configuration valid with the committed example environment.

/usr/bin/time -p bin/bundler-audit check --update
# PASS: RubySec commit 2faad0ccdfa19c7c57f965b90af99dd774eb0085; no vulnerabilities.

/usr/bin/time -p bin/bundler-audit check
# PASS: no vulnerabilities.

/usr/bin/time -p bin/importmap audit
# PASS: no vulnerable packages.

/usr/bin/time -p bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error
# PASS: 0 errors and 0 security warnings.

/usr/bin/time -p bundle outdated --strict
# PASS: Bundle up to date.

/usr/bin/time -p bin/importmap outdated
# PASS: no outdated packages.

bundle outdated
# Expected exit 1 during the residual review: only bindata 2.5.1 -> 3.0.0, constrained as documented above.

git diff --check
# PASS.

git status --short
# Clean after the completed Task 4 verification.
```
