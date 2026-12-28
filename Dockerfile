# Asakim: the web app and its server, on one address. Secrets come at start, never in here.
# The CI builds the web app of each commit (job `publish`): the server only fetches it, it never builds Flutter.
FROM node:22-slim AS web
ARG SOURCE_COMMIT
ADD https://github.com/Jean-claude21/asakim/releases/download/test/web-${SOURCE_COMMIT}.tar.gz /web.tar.gz
RUN mkdir /web && tar -xzf /web.tar.gz -C /web && test -f /web/main.dart.js

FROM node:22-slim
WORKDIR /app/server
ENV NODE_ENV=production PORT=3000 WEB_DIR=/app/web
COPY server/package.json server/package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY server/src ./src
COPY packages/asakim_engine/data /app/packages/asakim_engine/data
COPY --from=web /web /app/web
ARG SOURCE_COMMIT=dev
ENV APP_VERSION=$SOURCE_COMMIT
USER node
EXPOSE 3000
# /health never touches the database.
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:3000/health').then((r) => process.exit(r.ok ? 0 : 1), () => process.exit(1))"]
CMD ["node", "src/main.ts"]
