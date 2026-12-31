# Run inside the disposable production image via test/cli/container.sh.
require "vips"
require "psych"
require "net/http"

raise "Instance is populated" unless User.count.zero?
raise "Unexpected UID" unless Process.uid == 1000
raise "Writable application" if File.writable?(Rails.root.join("Gemfile"))
raise "Unexpected system tools" if %w[/bin/sh /bin/bash /sbin/apk /usr/bin/psql /usr/bin/curl /usr/bin/perl /usr/bin/gem /usr/bin/rdbg].any? { File.exist?(it) }
raise "Build-only gems present" if %w[kamal tailwindcss-ruby capybara selenium-webdriver rubocop].any? { Gem.loaded_specs.key?(it) }
asset = Rails.root.glob("public/assets/tailwind-*.css").first or raise "Missing Tailwind build"
homepage = Net::HTTP.get_response(URI("http://127.0.0.1:8080/"))
raise "Failed to render home page" unless homepage.code == "200" && homepage.body.include?(asset.basename.to_s)
css = Net::HTTP.get_response(URI("http://127.0.0.1:8080/assets/#{asset.basename}"))
raise "Failed to serve Tailwind" unless css.code == "200" && css.body.bytesize.positive?
raise "Wrong Psych" unless Gem.loaded_specs.fetch("psych").version.to_s == Psych::VERSION &&
  Gem::Version.new(Psych::VERSION) >= Gem::Version.new("5.5.5")

puts "Ruby #{RUBY_VERSION} / Rails #{Rails.version} / Psych #{Psych::VERSION} / libvips #{Vips.version_string}"
puts "PostgreSQL #{ActiveRecord::Base.connection.select_value('SHOW server_version')}"

user = User.create!(email_address: "test@example.invalid", password: SecureRandom.hex)
image = Vips::Image.black(1280, 640, bands: 3)
%w[jpeg png webp gif].each do |format|
  blob = ActiveStorage::Blob.create_and_upload!(
    io: StringIO.new(image.write_to_buffer(".#{format}")), filename: "test.#{format}", content_type: "image/#{format}"
  )
  user.avatar.attach(blob) if format == "jpeg"
  [ 480, 1200 ].each do |width|
    result = blob.variant(resize_to_limit: [ width, width ]).processed.download
    variant = Vips::Image.new_from_buffer(result, "")
    raise "Invalid #{format} variant" unless [ variant.width, variant.height ] == [ width, width / 2 ]
  end
end

profile = InstanceBackupProfile.create!(name: "Test", backup_kind: "full_archive")
run = profile.enqueue_run!(track_schedule: false)
90.times do
  break if %w[succeeded failed].include?(run.reload.status)
  sleep 1
end
raise "Queued backup did not succeed" unless run.status == "succeeded"
raise "Multiple workers running" unless SolidQueue::Process.where(kind: "Worker").count == 1
raise "Invalid backup" unless InstanceBackupArchiveValidator.new(run.file_path).call.valid?
FileUtils.cp(run.file_path, Rails.root.join("storage/check.zip"))
