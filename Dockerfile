# The index pins both linux/amd64 and linux/arm64. Refresh it with the Ruby pin.
ARG WOLFI_IMAGE=cgr.dev/chainguard/wolfi-base@sha256:dc17cfca41dcfd5aad6efab3e3c74708112ceef2f53f08fb09c9e5db8cb55127
ARG RUBY_VERSION=4.0.10
ARG ROASTNODE_VERSION=development
FROM ${WOLFI_IMAGE} AS base
# CI bypasses this stage's cache to refresh signed Wolfi packages on each release.
RUN apk update && apk upgrade

FROM base AS media
RUN apk add build-base pkgconf meson ninja-build glib-dev expat-dev libexif-dev \
    lcms2-dev libpng-dev libwebp-dev libimagequant-dev libjpeg-turbo-dev zlib-dev xz
WORKDIR /src
ADD --checksum=sha256:06d4d712f43439318adc6397b9977fed59249f2f0cd4e44e046e8289fe06b0e2 \
    https://codeload.github.com/dloebl/cgif/tar.gz/2dfb49c22fbe3894e46731f7e3b6ffa84311e44e cgif.tar.gz
ADD --checksum=sha256:a2eb91459bd12bbe25c5a76e186efb410f56291bec4b8939a40f80228c153464 \
    https://github.com/libvips/libvips/releases/download/v8.19.0/vips-8.19.0.tar.xz vips.tar.xz
COPY deploy/build-media /usr/local/bin/build-media
RUN --network=none build-media

FROM base AS gems
ARG RUBY_VERSION
RUN apk add "ruby-4.0~$RUBY_VERSION" "ruby-4.0-dev~$RUBY_VERSION" ruby4.0-bundler ruby4.0-psych \
    build-base pkgconf libffi-dev yaml-dev openssl-4.0-dev zlib-dev tzdata
WORKDIR /rails
ENV BUNDLE_DEPLOYMENT=1 BUNDLE_PATH=/gems BUNDLE_WITHOUT=development:test RAILS_ENV=production
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 3 --retry 3 && rm -rf /gems/ruby/*/cache

FROM gems AS build
COPY app app/
COPY bin/rails bin/jobs bin/thrust bin/rake bin/docker-entrypoint bin/
COPY config config/
COPY db db/
COPY lib lib/
COPY public public/
COPY vendor vendor/
COPY config.ru Rakefile ./
# The runtime has no /usr/bin/env. Keep bin/rails usable for compose exec and Thruster.
RUN sed -i '1s|^#!/usr/bin/env ruby$|#!/usr/bin/ruby|' bin/rails bin/jobs bin/thrust bin/rake && \
    mkdir -p tmp log storage && \
    SECRET_KEY_BASE_DUMMY=1 ROASTNODE_WEBAUTHN_ORIGIN=https://build.roastnode.invalid \
      RAILS_GROUPS=build ruby bin/rails assets:precompile && \
    BUNDLE_WITHOUT=development:test:build bundle clean --force && \
    rm -rf tmp/* && chown 1000:1000 tmp storage log

FROM base AS filesystem
ARG RUBY_VERSION
# Start with an empty root, keeping the APK database for the SBOM.
RUN mkdir -p /runtime/etc/apk && cp -a /etc/apk/keys /etc/apk/repositories /runtime/etc/apk/ && \
    apk add --initdb --no-scripts --no-cache --root /runtime \
      "ruby-4.0~$RUBY_VERSION" ruby4.0-bundler ruby4.0-psych ca-certificates-bundle tzdata \
      glib libexpat1 libexif-libs libpng16-16 libjpeg-turbo libwebp libimagequant0.4 liblcms2-2 zlib && \
    chroot /runtime /usr/bin/ruby -e 'abort unless RUBY_VERSION == ARGV.first' "$RUBY_VERSION"

# Wolfi ships patched gems alongside older Ruby defaults. Remove fallback code
# and native extensions before copying layers. Rails uses the locked console
# gems from /gems, so omit Ruby's bundled development tools and OS utilities.
RUN rm -rf /runtime/usr/lib/ruby/4.0.0/psych /runtime/usr/lib/ruby/4.0.0/psych.rb \
      /runtime/usr/lib/ruby/4.0.0/*-linux-gnu/psych.so \
      /runtime/usr/lib/ruby/4.0.0/*-linux-gnu/stringio.so \
      /runtime/usr/lib/ruby/gems/4.0.0/specifications/default/psych-*.gemspec \
      /runtime/usr/lib/ruby/gems/4.0.0/specifications/default/stringio-*.gemspec \
      /runtime/usr/lib/ruby/gems/4.0.0/plugins/rdoc_plugin.rb && \
    cd /runtime/usr/lib/ruby/gems/4.0.0 && \
    for gem in debug irb minitest power_assert rbs rdoc reline repl_type_completor test-unit typeprof; do \
      rm -rf "gems/$gem"-[0-9]* "specifications/$gem"-[0-9]*.gemspec extensions/*/*/"$gem"-[0-9]*; \
    done && \
    cd / && find /runtime/usr/bin -mindepth 1 ! -name ruby ! -name bundle ! -name bundler ! -name ld.so -delete && \
    mkdir -p /runtime/home/rails && \
    echo 'rails:x:1000:1000:Rails:/home/rails:/sbin/nologin' >> /runtime/etc/passwd && \
    echo 'rails:x:1000:' >> /runtime/etc/group && \
    chroot /runtime /usr/bin/ruby -rpsych -rstringio -e 'abort if Gem::Version.new(Psych::VERSION) < Gem::Version.new("5.5.5")'

FROM scratch
ARG ROASTNODE_VERSION
COPY --from=filesystem /runtime /
COPY --from=media /runtime /
COPY --from=build /gems /gems
COPY --from=build /rails /rails
ENV PATH=/usr/bin:/bin HOME=/home/rails LANG=C.UTF-8 RAILS_ENV=production \
    BUNDLE_DEPLOYMENT=1 BUNDLE_PATH=/gems BUNDLE_WITHOUT=development:test:build \
    BOOTSNAP_READONLY=1 ROASTNODE_VERSION="${ROASTNODE_VERSION}"
WORKDIR /rails
USER 1000:1000
RUN --network=none ["/usr/bin/ruby", "-rbundler/setup", "-rpsych", "-rpg", "-rvips", "-e", "abort unless Psych::VERSION == Gem.loaded_specs.fetch('psych').version.to_s && Gem::Version.new(Psych::VERSION) >= Gem::Version.new('5.5.5')"]
ENTRYPOINT ["/usr/bin/ruby", "/rails/bin/docker-entrypoint"]
EXPOSE 80
CMD ["./bin/thrust", "./bin/rails", "server"]
