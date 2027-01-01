# build stage
FROM node:lts-alpine AS build-stage
RUN apk add git
# enable pnpm from nodejs corepack
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable pnpm
# copy package
WORKDIR /app
COPY pnpm-lock.yaml ./
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
  pnpm fetch --frozen-lockfile --prod ;
# copy package.json and install packages
COPY package.json ./
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
  pnpm install --frozen-lockfile --offline --prod ;
# copy src and assets
COPY . .
# build
RUN pnpm run build

# production stage
FROM nginx/nginx-unprivileged:alpine-slim AS production-stage
# copy html files
COPY --from=build-stage --chown=101:101 /app/dist /usr/share/nginx/html
# copy nginx conf
COPY --chmod=755 ./docs/docker/998-update-local.js.sh /docker-entrypoint.d/998-update-local.js.sh
COPY --chown=101:101 ./docs/docker/default.conf.template /etc/nginx/templates/default.conf.template
# set environment variables
ENV APP_NAME=
ENV APP_WS=ws://localhost/xmpp-websocket
ENV APP_REGISTERED_ACCESS=1
ENV APP_GUEST_ACCESS=1
ENV XMPP_ANON_HOST=
ENV APP_IS_TRANSPORTS_USER_ALLOWED=0
ENV APP_HTTP_AUTODISCOVERY=0
ENV APP_RESOURCE=
ENV APP_DEFAULT_DOMAIN=localhost
ENV APP_DEFAULT_MUC=
ENV APP_IS_STYLING_DISABLED=0
ENV APP_HAS_SENDING_ENTER_KEY=0
ENV APP_PINNED_MUCS=
ENV APP_LOGO_URL=
ENV APP_GUEST_DESCRIPTION=
ENV APP_SSO_ENDPOINT=
ENV APP_SSO_JID_HEADER=
ENV APP_SSO_PASSWORD_HEADER=
ENV XMPP_CONNECT_TIMEOUT=
ENV XMPP_WS=http://localhost:5280/xmpp-websocket
EXPOSE 8080/tcp

# Tag image
ARG GIT_COMMIT=unspecified
ARG BUILD_DATE
ARG VERSION=unspecified
LABEL org.opencontainers.image.title="xmpp-web"
LABEL org.opencontainers.image.vendor="nioc"
LABEL org.opencontainers.image.description="Lightweight web chat client for XMPP server"
LABEL org.opencontainers.image.licenses="AGPL-3.0-or-later"
LABEL org.opencontainers.image.source="https://github.com/nioc/xmpp-web"
LABEL org.opencontainers.image.url="https://github.com/nioc/xmpp-web"
LABEL org.opencontainers.image.revision=$GIT_COMMIT
LABEL org.opencontainers.image.created=$BUILD_DATE
LABEL org.opencontainers.image.version=$VERSION
LABEL maintainer="nioc <dev@nioc.eu>"
