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

COPY --from=ghcr.io/luzifer-docker/pnpm:v11.29.1@sha256:df7fa4d7df07612cc0df52516a1afd5c5ddb77c92e92fa2d74c15c5b79459865 / /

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
