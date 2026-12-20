FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS gobuild

ENV GOBIN=/rootfs/usr/bin

RUN <<-EOF
  set -ex
  apk --no-cache add \
    git

  install -dm0755 ${GOBIN}
  go install github.com/Luzifer/gziphttp@v0.1.6
EOF


FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS nodebuild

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
