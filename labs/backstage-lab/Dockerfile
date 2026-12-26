# syntax=docker/dockerfile:1

ARG BUILD_IMAGE=node:24-trixie-slim 
ARG RUNTIME_IMAGE=dhi.io/node:24-alpine3.23

#stage 1: compilation env

FROM ${BUILD_IMAGE} AS toolchain

USER root

ENV PYTHON=/usr/bin/python3
ENV HOME=/home/node

RUN if command -v apk >/dev/null 2>&1; then \
       apk add --no-cache \
           python3 \
           g++ \
           make \
           sqlite-dev \
           git; \
    else \
        apt-get update && \
        apt-get install -y --no-install-recommends \
            python3 \
            g++ \
            make \
            libsqlite3-dev \
            git && \
        rm -rf /var/lib/apt/lists/* && \
        npm install -g corepack && \
        corepack enable; \
    fi

RUN mkdir -p /app /home/node && \
    chown 1000:1000 /app /home/node

WORKDIR /app

USER 1000:1000

#stage 2: build the application

FROM toolchain AS build
COPY --chown=1000:1000 . .
RUN yarn install --immutable
RUN yarn tsc 
RUN yarn --cwd packages/backend build 

#stage 3: install production dependencies

FROM toolchain AS production

COPY --from=build --chown=1000:1000 \
     /app/.yarn ./.yarn

COPY --from=build --chown=1000:1000 \
     /app/.yarnrc.yml \
     /app/package.json \
     /app/backstage.json \
     /app/yarn.lock ./

COPY --from=build --chown=1000:1000 \
     /app/packages/backend/dist/skeleton.tar.gz ./

RUN tar -xzf skeleton.tar.gz && \
    rm skeleton.tar.gz 

RUN yarn workspaces focus --all --production

COPY --from=build --chown=1000:1000 \
     /app/packages/backend/dist/bundle.tar.gz ./

RUN tar -xzf bundle.tar.gz && \
    rm bundle.tar.gz

COPY --from=build --chown=1000:1000 \
     /app/examples ./examples

COPY --from=build --chown=1000:1000 \
     /app/app-config.yaml ./

ENV NODE_ENV=production 

EXPOSE 7007

CMD ["node", "packages/backend", "--config", "app-config.yaml"]

#stage 4: prepare minimal runtime file

FROM production AS runtime-files

USER root

RUN mkdir -p /runtime/app /runtime/libs && \
    cp -a /app/node_modules /runtime/app/ && \
    cp -a /app/packages /runtime/app/ && \
    cp -a /app/examples /runtime/app/ && \
    cp -a /app/package.json /runtime/app/ && \
    cp -a /app/app-config.yaml /runtime/app/ && \
    if [ -d /app/plugins ]; then \
        cp -a /app/plugins /runtime/app/; \
    fi && \
    cp -L /usr/lib/libsqlite3.so.0 \
        /runtime/libs/libsqlite3.so.0 

#stage 5: hardened production runtime

FROM ${RUNTIME_IMAGE} AS hardened

WORKDIR /app

COPY --from=runtime-files --chown=1000:1000 \
     /runtime/app/ /app/

COPY --from=runtime-files \
     /runtime/libs/libsqlite3.so.0 \
     /usr/lib/libsqlite3.so.0

ENV NODE_ENV=production

USER 1000:1000

EXPOSE 7007

CMD ["node", "packages/backend", "--config", "app-config.yaml"]



