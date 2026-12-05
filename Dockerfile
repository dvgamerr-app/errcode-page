FROM --platform=$BUILDPLATFORM oven/bun:1.4.5 AS build

WORKDIR /app

COPY package.json bun.lock .npmrc ./
RUN bun install --frozen-lockfile

COPY . .
RUN bun run build

FROM caddy:2.11.9@sha256:4851e54a46b206517c574821bb5cc67f170d2156041e9fbc4c9193b45e84a75b

RUN mkdir -p /var/log/caddy && chown -R 10001:10001 /config /data /var/log/caddy
USER 10001:10001
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD ["wget", "-q", "-O", "/dev/null", "http://127.0.0.1:9000/health"]
ENV ERROR_CODE=502

WORKDIR /var/www/html

COPY ./Caddyfile /etc/caddy/Caddyfile
COPY --from=build /app/build/index.html \
  /app/build/favicon.ico \
  /app/build/robots.txt \
  /app/build/llms.txt \
  ./
COPY --from=build /app/build/_app ./_app
