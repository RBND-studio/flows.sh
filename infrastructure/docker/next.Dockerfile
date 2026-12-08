FROM node:26 AS base

FROM base AS builder
# Set working directory
WORKDIR /app
RUN npm install -g turbo
COPY . .
ARG APP
RUN turbo prune ${APP} --docker

# Add lockfile and package.json's of isolated subworkspace
FROM base AS installer
WORKDIR /app

# First install the dependencies (as they change less often)
COPY .gitignore .gitignore
# We cannot use json output because `prepare` script is missing the pandacss config file
# COPY --from=builder /app/out/json/ .
COPY --from=builder /app/out/pnpm-lock.yaml .
COPY --from=builder /app/out/full/ .


RUN npm install -g corepack && corepack enable pnpm
RUN pnpm install --frozen-lockfile


# Build the project
ARG APP
RUN pnpm turbo run build --filter=${APP}...

FROM node:26-slim AS runner
RUN apt-get -y update && apt-get install -y libpq5 libjemalloc2 --no-install-recommends

# glibc malloc fragments under sharp (next/image) and never returns the memory to the OS, use jemalloc instead
# https://sharp.pixelplumbing.com/install#linux-memory-allocator
RUN ln -s "$(find /usr/lib -name libjemalloc.so.2 | head -1)" /usr/lib/libjemalloc.so.2
ENV LD_PRELOAD=/usr/lib/libjemalloc.so.2
WORKDIR /app

# Don't run production as root
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs
USER nextjs

ARG APP
RUN cp /app/apps/${APP}/next.config.js . || true
RUN cp /app/apps/${APP}/next.config.mjs . || true
COPY --from=installer /app/apps/${APP}/package.json .

# Automatically leverage output traces to reduce image size
# https://nextjs.org/docs/advanced-features/output-file-tracing
COPY --from=installer --chown=nextjs:nodejs /app/apps/${APP}/.next/standalone ./
COPY --from=installer --chown=nextjs:nodejs /app/apps/${APP}/.next/static ./apps/${APP}/.next/static
COPY --from=installer --chown=nextjs:nodejs /app/apps/${APP}/public ./apps/${APP}/public

ENV SERVER_FILE=apps/${APP}/server.js

CMD ["sh", "-c", "node --enable-experimental-regexp-engine-on-excessive-backtracks $SERVER_FILE"]
