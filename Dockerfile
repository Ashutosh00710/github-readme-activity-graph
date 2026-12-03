# Self-host image for github-readme-activity-graph (serves /graph on PORT).
# Built by .github/workflows/build-selfhost-image.yml and deployed by the
# wielandtech-labs/w_homelab repo next to github-readme-stats.
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
# tsc only needs typescript and the @types packages. --omit=optional and
# --ignore-scripts skip the workerd/esbuild platform binaries that upstream's
# wrangler (Cloudflare Worker deploys) pulls in.
RUN npm ci --no-audit --no-fund --omit=optional --ignore-scripts
COPY tsconfig.json ./
COPY src ./src
# src/worker.ts is the Cloudflare Worker entry; the self-host image runs main.js.
RUN npx tsc -p tsconfig.json && test -f dist/main.js \
    && rm -f dist/worker.js dist/worker.js.map

FROM node:24-alpine
ENV NODE_ENV=production \
    PORT=5100
WORKDIR /app
COPY package.json package-lock.json ./
# typescript, ts-node, nodemon, supertest and the @types packages are
# devDependencies in this fork (upstream lists them under dependencies).
# Then drop npm: it is only needed to install, its bundled brace-expansion and
# undici carry High CVEs, and nothing runs npm/npx at runtime.
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force \
    && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
COPY --from=build /app/dist ./dist
# Numeric uid:gid of the image's `node` user, so a pod-level runAsNonRoot can verify it.
USER 1000:1000
EXPOSE 5100
CMD ["node", "dist/main.js"]
