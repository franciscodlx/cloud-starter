# syntax=docker/dockerfile:1.7
# ---- Build: compila TypeScript con todas las dependencias ----
FROM node:22.12.0-bookworm-slim AS build
WORKDIR /app
# El corepack que trae Node 22.12 no reconoce las llaves de firma actuales de npm.
RUN npm install -g corepack@0.34.0 && corepack enable
COPY package.json pnpm-lock.yaml ./
RUN --mount=type=cache,target=/root/.local/share/pnpm/store pnpm install --frozen-lockfile --ignore-scripts
COPY tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN pnpm run build && pnpm prune --prod --ignore-scripts

# ---- Runtime: distroless, sin shell ni gestor de paquetes, usuario no root ----
FROM gcr.io/distroless/nodejs22-debian13:nonroot AS runtime
ARG VERSION=0.0.0-dev
ARG REVISION=unknown
LABEL org.opencontainers.image.title="cloud-starter" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}"
WORKDIR /app
ENV NODE_ENV=production \
    PORT=8080 \
    SERVICE_VERSION=${VERSION} \
    NODE_OPTIONS="--enable-source-maps"
COPY --from=build --chown=nonroot:nonroot /app/node_modules ./node_modules
COPY --from=build --chown=nonroot:nonroot /app/dist ./dist
COPY --chown=nonroot:nonroot package.json ./
USER nonroot
EXPOSE 8080
# La imagen distroless no tiene curl: el healthcheck lo hace el orquestador (ALB / Container Apps probes).
ENTRYPOINT ["/nodejs/bin/node", "--import", "./dist/infrastructure/observability/telemetry.js", "dist/main.js"]
