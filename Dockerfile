# Build stage
FROM golang:1.23 AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go build -ldflags="-s -w" -o /dm-mcp-server ./

# Runtime stage
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=builder /dm-mcp-server /usr/local/bin/dm-mcp-server

ENV DM_PORT=5236

ENTRYPOINT ["dm-mcp-server"]
