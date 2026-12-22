# syntax=docker/dockerfile:1
# review-o 微服务镜像
FROM golang:1.26.9-alpine AS builder

ENV GO111MODULE=on \
    CGO_ENABLED=0 \
    GOOS=linux \
    GOPROXY=${GOPROXY}

WORKDIR /build

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod \
    go mod download

COPY . .

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    go build -o review-o ./cmd/review-o

FROM alpine:3.22

COPY --from=builder /build/review-o /

ENTRYPOINT ["/review-o"]
