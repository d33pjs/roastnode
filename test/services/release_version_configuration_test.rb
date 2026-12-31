require "minitest/autorun"
require "bundler"
require "pathname"
require "yaml"

class ReleaseVersionConfigurationTest < Minitest::Test
  ROOT = Pathname.new(File.expand_path("../..", __dir__))

  def test_runtime_excludes_ruby2shell_vulnerable_releases
    selected_version = Gem::Version.new(ROOT.join(".ruby-version").read.strip)

    assert_operator selected_version, :>=, Gem::Version.new("4.0.10"),
      "GHSA-34m4-m9fh-gqp5 requires Ruby 4.0.10 or later on the selected runtime line"
  end

  def test_release_builder_uses_public_cache_before_pulling_qemu_and_for_buildkit
    workflow = YAML.load_file(ROOT.join(".github/workflows/release-container.yml"), aliases: true)
    steps = workflow.fetch("jobs").fetch("publish").fetch("steps")
    cache_index = steps.index { |step| step["name"] == "Configure public Docker Hub cache" }
    qemu_index = steps.index { |step| step["name"] == "Set up QEMU" }
    refute_nil cache_index, "Host pulls must use the public cache before QEMU setup"
    assert_operator cache_index, :<, qemu_index
    assert_includes steps[cache_index].fetch("run"), 'config["registry-mirrors"]'
    assert_includes steps[cache_index].fetch("run"), "https://mirror.gcr.io"
    assert_includes steps[cache_index].fetch("run"), "sudo systemctl restart docker"
    qemu = steps[qemu_index]
    assert_match(%r{\Amirror\.gcr\.io/tonistiigi/binfmt@sha256:[0-9a-f]{64}\z}, qemu.fetch("with", {}).fetch("image", ""))
    buildx = steps.find { |step| step["name"] == "Set up Docker Buildx" }
    assert_match(%r{image=mirror\.gcr\.io/moby/buildkit@sha256:[0-9a-f]{64}}, buildx.fetch("with").fetch("driver-opts", ""))
    assert_includes buildx.fetch("with").fetch("buildkitd-config-inline"), '[registry."docker.io"]'
    assert_includes buildx.fetch("with").fetch("buildkitd-config-inline"), 'mirrors = ["mirror.gcr.io"]'
  end

  def test_release_container_image_bakes_release_tag_as_default_app_version
    dockerfile = ROOT.join("Dockerfile").read

    assert_match(/^ARG ROASTNODE_VERSION=development$/, dockerfile)
    assert_match(%r{^ARG WOLFI_IMAGE=cgr.dev/chainguard/wolfi-base@sha256:[0-9a-f]{64}$}, dockerfile)
    assert_match(/^FROM scratch\nARG ROASTNODE_VERSION/, dockerfile)
    assert_match(/ROASTNODE_VERSION="\$\{ROASTNODE_VERSION\}"/, dockerfile)
    assert_equal ROOT.join(".ruby-version").read.strip, dockerfile[/^ARG RUBY_VERSION=(.+)$/, 1]

    workflow = YAML.load_file(ROOT.join(".github/workflows/release-container.yml"), aliases: true)
    build_step = workflow.fetch("jobs").fetch("publish").fetch("steps").find { |step| step["name"] == "Build and push image" }

    assert_match(/\Adocker\/build-push-action@[0-9a-f]{40}\z/, build_step.fetch("uses"))
    assert_equal true, build_step.fetch("with").fetch("pull", false)
    assert_equal "base", build_step.fetch("with").fetch("no-cache-filters", nil),
      "Release package upgrades must run even when the Wolfi base digest is unchanged"
    assert_equal "linux/amd64,linux/arm64", build_step.dig("with", "platforms")
    assert_equal %w[amd64 arm64], YAML.load_file(ROOT.join("config/deploy.yml")).dig("builder", "arch")
    assert_equal true, build_step.dig("with", "sbom")
    assert_includes build_step.fetch("with").fetch("build-args"), "ROASTNODE_VERSION=${{ env.RELEASE_TAG }}"
    metadata_step = workflow.fetch("jobs").fetch("publish").fetch("steps").find { |step| step["name"] == "Extract Docker metadata" }
    assert_includes metadata_step.fetch("with").fetch("labels"), "org.opencontainers.image.revision=${{ steps.source.outputs.sha }}"
  end

  def test_release_checks_both_platforms_and_preserves_container_sbom_uploads
    steps = YAML.load_file(ROOT.join(".github/workflows/release-container.yml")).dig("jobs", "publish", "steps")
    smoke = steps.index { |step| step["run"]&.include?("test/cli/container.sh") }
    assert_operator smoke, :<, steps.index { |step| step["name"] == "Sign image digest" }
    assert_includes steps[smoke]["run"], "for arch in amd64 arm64"

    check = steps.index { |step| step["run"]&.include?("script/check-container-sbom.jq") }
    assert_operator check, :<, steps.index { |step| step["name"] == "Sign image digest" }
    %w[CDX SPDX].each do |format|
      filename = "CONTAINER_#{format}_SBOM"
      generation = steps.index { |step| step.dig("with", "output-file")&.include?(filename) }
      upload = steps.index { |step| step["run"]&.include?("file=@${#{filename}}") }
      assert_operator generation, :<, check
      assert_operator check, :<, upload
    end
  end

  def test_external_workflow_actions_are_pinned_to_immutable_commits
    workflow_paths = ROOT.glob("{.github,.gitea}/workflows/*.{yml,yaml}")

    workflow_paths.each do |path|
      workflow = YAML.load_file(path, aliases: true)
      workflow.fetch("jobs").each_value do |job|
        job.fetch("steps", []).each do |step|
          action = step["uses"]
          next unless action
          next if action.start_with?("./")

          assert_match(/@[0-9a-f]{40}\z/, action, "#{path.relative_path_from(ROOT)} must pin #{action} to a full commit SHA")
        end
      end
    end
  end

  def test_gitea_release_sboms_use_dedicated_step_scoped_credentials
    source = ROOT.join(".gitea/workflows/source-sbom.yml").read
    workflow = YAML.safe_load(source)
    assert_equal({ "push" => { "tags" => [ "v*.*.*" ] }, "workflow_dispatch" => nil }, workflow.fetch("on"))
    refute_match(/\bEXODOS_API_(URL|TOKEN)\b/, source)

    jobs = workflow.fetch("jobs")
    assert_equal %w[cdxgen syft], jobs.dig("source-sbom", "strategy", "matrix", "generator")
    %w[EBM_BINARY_URL EBM_BINARY_SHA256 ROASTNODE_EXODOS_EBM_INVENTORYROOT_ID].each do |setting|
      assert_includes jobs.dig("bometheus", "if"), "vars.#{setting} != ''"
    end

    assert_equal 2, source.scan(/secrets\.ROASTNODE_EXODOS_API_TOKEN/).size
    assert_equal 1, source.scan(/secrets\.ROASTNODE_PACKAGE_READ_TOKEN/).size
    { "source-sbom" => %w[CDXGEN SYFT], "bometheus" => %w[EBM] }.each do |job, generators|
      upload = jobs.dig(job, "steps").find { |step| step["run"]&.start_with?("script/upload-source-sbom ") }
      assert_equal "${{ secrets.ROASTNODE_EXODOS_API_TOKEN }}", upload.dig("env", "ROASTNODE_EXODOS_API_TOKEN")
      generators.each do |generator|
        key = "ROASTNODE_EXODOS_#{generator}_INVENTORYROOT_ID"
        assert_equal "${{ vars.#{key} }}", upload.dig("env", key)
      end
    end
    download = jobs.dig("bometheus", "steps").find { |step| step["run"] == "script/download-bometheus" }
    assert_equal "${{ secrets.ROASTNODE_PACKAGE_READ_TOKEN }}", download.dig("env", "ROASTNODE_PACKAGE_READ_TOKEN")
  end

  def test_development_and_ci_keep_the_existing_postgresql_major
    selected_image = "postgres:17.12"

    development_compose = YAML.load_file(ROOT.join("compose.yaml"), aliases: true)
    gitea_ci = YAML.load_file(ROOT.join(".gitea/workflows/ci.yml"), aliases: true)

    assert_equal selected_image, development_compose.fetch("services").fetch("postgres").fetch("image")
    assert_equal selected_image, gitea_ci.fetch("jobs").fetch("ci").fetch("services").fetch("postgres").fetch("image")
  end

  def test_production_database_is_separate_from_initialization_and_legacy_storage
    services = YAML.load_file(ROOT.join("deploy/compose.production.yml"), aliases: true).fetch("services")
    db = services.fetch("postgres")
    init = services.fetch("postgres-init")
    assert_match(/POSTGRES_IMAGE:\?/, db.fetch("image"))
    assert_equal db.fetch("image"), init.dig("build", "args", "POSTGRES_IMAGE")
    assert_equal %w[provision], init.fetch("profiles")
    assert_equal "none", init.fetch("network_mode")
    assert_equal [ "postgres_wolfi19:/var/lib/postgresql/data" ], db.fetch("volumes")
    assert_equal db.fetch("volumes"), init.fetch("volumes")
    assert_equal "70:70", db.fetch("user")
    assert db.fetch("read_only")
    assert_equal [ "ALL" ], db.fetch("cap_drop")
    assert_includes db.fetch("security_opt"), "no-new-privileges:true"
    refute db.key?("environment")
    refute db.key?("ports")
    assert_equal "CMD", db.dig("healthcheck", "test", 0)
  end

  def test_release_includes_both_database_architectures_and_signed_database_sboms
    jobs = YAML.load_file(ROOT.join(".github/workflows/release-container.yml")).fetch("jobs")
    assert_equal %w[amd64 arm64], jobs.dig("database", "strategy", "matrix", "include").map { it.fetch("arch") }
    assert_equal "database", jobs.dig("publish", "needs")
    steps = jobs.dig("publish", "steps").to_h { [ it["name"], it ] }
    assert_includes steps.dig("Sign image digest", "run"), "PG_DIGEST"
    assert_includes steps.dig("Write image digest asset", "run"), "postgres_image="
    assert_includes steps.dig("Test both release containers before signing", "run"), "PG_DIGEST"
    %w[PG_CDX_SBOM PG_SPDX_SBOM].each do |report|
      assert_includes steps.dig("Attach SBOM and digest to GitHub Release", "run"), report
    end
  end

  def test_dependency_audit_package_counts_match_the_lockfile
    lockfile = Bundler::LockfileParser.new(ROOT.join("Gemfile.lock").read)
    spec_names = lockfile.specs.map(&:name).uniq
    dependency_names = lockfile.dependencies.keys
    locked_direct_names = spec_names & dependency_names
    transitive_names = spec_names - dependency_names
    unlocked_declaration_names = dependency_names - spec_names
    audit = ROOT.join("security-report/dependency-audit.md").read

    assert_equal [ "tzinfo-data" ], unlocked_declaration_names
    assert_includes audit,
      "- Ruby packages: #{spec_names.size} unique locked specs: #{dependency_names.size} Gemfile declarations, " \
      "#{locked_direct_names.size} locked direct specs, and #{transitive_names.size} transitive specs. " \
      "`tzinfo-data` is declared but not locked for the selected platforms."
  end
end
