FROM node:26-slim AS base

FROM base AS builder
WORKDIR /app

RUN npm install -g turbo
COPY . .
RUN turbo prune ui --docker


FROM base AS installer
WORKDIR /app

COPY .gitignore .gitignore

# We cannot use json output because `prepare` script is missing the pandacss config file
# COPY --from=builder /app/out/json/ .
COPY --from=builder /app/out/pnpm-lock.yaml .
COPY --from=builder /app/out/full/ .


RUN npm install -g corepack && corepack enable pnpm
RUN pnpm install --frozen-lockfile

RUN pnpm --filter ui storybook:build

FROM nginx:alpine AS runner

COPY --from=installer /app/packages/ui/storybook-static /usr/share/nginx/html
