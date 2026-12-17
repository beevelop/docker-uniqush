FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:5f45016684b61f62471a0fb44e9f5db16a4583df2cd2897c8e601123415c124d AS build

WORKDIR /src

# Uniqush 2.12.0 source, pinned to its upstream release commit.
ADD --checksum=sha256:92f2c22c4ec83e385bac7c540159cef49640cf11952a685b4e3534f7ad31c999 \
    https://codeload.github.com/uniqush/uniqush-push/tar.gz/7512f59116e45e13010da52164d97b349d488582 \
    /tmp/uniqush-push.tar.gz

ARG TARGETOS
ARG TARGETARCH
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    tar -xzf /tmp/uniqush-push.tar.gz --strip-components=1 \
    && CGO_ENABLED=0 GOOS="$TARGETOS" GOARCH="$TARGETARCH" \
        go build -mod=readonly -trimpath -ldflags='-s -w' -o /out/uniqush-push .

FROM beevelop/base:latest@sha256:8e682fb6f6abe215afe6c64215dd09ec7207afce3518870f8940fd046b8cc09f

LABEL org.opencontainers.image.source="https://github.com/beevelop/docker-uniqush" \
      org.opencontainers.image.description="Uniqush push notification server with Redis storage"

ENV UNIQUSH_VERSION=2.12.0

WORKDIR /opt/uniqush

COPY --from=build /out/uniqush-push /usr/bin/uniqush-push
COPY --from=build /src/LICENSE /usr/share/doc/uniqush-push/copyright
COPY uniqush-push.conf ./

EXPOSE 9898
HEALTHCHECK --timeout=5s --start-period=30s CMD ["uniqush-push", "-config", "/opt/uniqush/uniqush-push.conf", "-healthcheck"]
CMD ["uniqush-push", "-config", "/opt/uniqush/uniqush-push.conf"]
