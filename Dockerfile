FROM golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS gobuild

ENV GOBIN=/rootfs/usr/bin

RUN <<-EOF
  set -ex
  apk --no-cache add \
    git

  install -dm0755 ${GOBIN}
  go install github.com/Luzifer/gziphttp@v0.1.6
EOF


FROM node:26.15.0-alpine@sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e AS nodebuild

COPY --from=ghcr.io/luzifer-docker/pnpm:v11.29.0@sha256:d7719dc796241f09f9f505eedd5b82ceed0fb0c24db3c0b211478985820c8a4d / /

COPY . /src
WORKDIR /src

RUN <<-EOF
  set -ex

  apk --no-cache add \
    make

  make prod

  install -Dm0644 -t /rootfs/usr/share/webtotp \
    dist/*
EOF

COPY --from=gobuild /rootfs/ /rootfs/


FROM scratch AS final

COPY --from=nodebuild /rootfs/ /

USER 13337
ENTRYPOINT ["/usr/bin/gziphttp"]
CMD ["-d", "/usr/share/webtotp"]
