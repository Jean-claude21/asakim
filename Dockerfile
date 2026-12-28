# Asakim: the web app and its server, on one address. Secrets come at start, never in here.
FROM debian:12-slim AS web
RUN apt-get update && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch 3.47.5 https://github.com/flutter/flutter.git /flutter
ENV PATH=/flutter/bin:$PATH CI=true
RUN flutter config --no-analytics --enable-web && flutter precache --web --no-android --no-ios
WORKDIR /app
COPY . .
ARG ASAKIM_URL=https://asakim-staging.kete.digital
RUN flutter pub get && cd apps/asakim \
 && flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --dart-define=ASAKIM_URL=$ASAKIM_URL

FROM node:22-slim
WORKDIR /app/server
ARG SOURCE_COMMIT=dev
ENV NODE_ENV=production APP_VERSION=$SOURCE_COMMIT PORT=3000 WEB_DIR=/app/web
COPY server/package.json server/package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY server/src ./src
COPY packages/asakim_engine/data /app/packages/asakim_engine/data
COPY --from=web /app/apps/asakim/build/web /app/web
USER node
EXPOSE 3000
# /health never touches the database.
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:3000/health').then((r) => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
CMD ["node", "src/main.ts"]
