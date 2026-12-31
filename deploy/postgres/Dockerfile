# The builder and runtime share a glibc ABI. Keep the index pin in sync with Rails.
ARG WOLFI_IMAGE=cgr.dev/chainguard/wolfi-base@sha256:dc17cfca41dcfd5aad6efab3e3c74708112ceef2f53f08fb09c9e5db8cb55127
FROM ${WOLFI_IMAGE} AS base
RUN apk update && apk upgrade

FROM base AS build
RUN apk add build-base bison flex perl bzip2 openssl-4.0-dev zlib-dev zstd-dev lz4-dev
WORKDIR /src
ADD --checksum=sha256:a89fd70efbad6a08c7dbed8d4872e3af30170d9e5ca9dc7906523be95b4e692d \
    https://ftp.postgresql.org/pub/source/v19.0/postgresql-19.0.tar.bz2 postgres.tar.bz2
RUN tar -xjf postgres.tar.bz2 --strip-components=1
# Roastnode uses libc en_US.utf8, PL/pgSQL and no third-party extensions.
# Attach package metadata to the server for Syft's ELF cataloger.
RUN --network=none ./configure --prefix=/usr/local/pgsql --without-icu --without-readline \
      --with-ssl=openssl --with-lz4 --with-zstd --with-system-tzdata=/usr/share/zoneinfo \
      CFLAGS="-O2 -fstack-protector-strong -fstack-clash-protection -D_FORTIFY_SOURCE=3 -fPIE" \
      LDFLAGS="-Wl,-z,relro,-z,now" && \
    make -s -j4 && make -s install DESTDIR=/install

# Retain administration, backup and recovery tools. Only the temporary bootstrap
# image supplies the shell needed by initdb and pg_ctl.
FROM build AS package
RUN cd /install/usr/local/pgsql && \
    rm -rf include share/doc share/man lib/pgxs lib/pkgconfig lib/*.a && \
    for file in bin/*; do case "${file##*/}" in \
      postgres|initdb|pg_ctl|psql|pg_dump|pg_dumpall|pg_restore|pg_isready|pg_controldata|pg_checksums|createdb|pg_amcheck) ;; \
      *) rm "$file" ;; esac; done && \
    strip --strip-unneeded bin/* lib/*.so* && \
    cp /src/COPYRIGHT share/COPYRIGHT && \
    printf '%s' '{"type":"generic","name":"postgresql","version":"19.0","license":"PostgreSQL"}' > /tmp/metadata && \
    perl -e 'local $/; $d=<>."\0"; print pack("V3",4,length($d),0xcafe1a7e),"FDO\0",$d,"\0"x(-length($d)%4)' /tmp/metadata > /tmp/note && \
    objcopy --add-section .note.package=/tmp/note --set-section-alignment .note.package=4 bin/postgres && \
    readelf -n bin/postgres | grep -q FDO

FROM base AS filesystem
RUN mkdir -p /runtime/etc/apk && cp -a /etc/apk/keys /etc/apk/repositories /runtime/etc/apk/ && \
    apk add --initdb --no-scripts --no-cache --root /runtime \
      glibc-2.44-locale-en tzdata openssl-4.0-libssl liblz4-1 libzstd1 zlib ca-certificates-bundle && \
    rm -rf /runtime/usr/bin/* && \
    mkdir -p /runtime/var/lib/postgresql/data /runtime/var/run/postgresql /runtime/tmp && \
    echo 'postgres:x:70:70:PostgreSQL:/var/lib/postgresql:/sbin/nologin' >> /runtime/etc/passwd && \
    echo 'postgres:x:70:' >> /runtime/etc/group && \
    chown -R 70:70 /runtime/var/lib/postgresql /runtime/var/run/postgresql && \
    chmod 0700 /runtime/var/lib/postgresql/data && chmod 1777 /runtime/tmp

FROM scratch
COPY --from=filesystem /runtime /
COPY --from=package /install /
ENV PATH=/usr/local/pgsql/bin:/usr/bin:/bin PGDATA=/var/lib/postgresql/data \
    LANG=en_US.utf8 PGHOST=/var/run/postgresql HOME=/var/lib/postgresql
USER 70:70
RUN --network=none ["/usr/local/pgsql/bin/postgres", "--version"]
EXPOSE 5432
STOPSIGNAL SIGINT
ENTRYPOINT ["/usr/local/pgsql/bin/postgres"]
CMD ["-c", "listen_addresses=*", "-c", "unix_socket_directories=/var/run/postgresql", "-c", "jit=off"]
