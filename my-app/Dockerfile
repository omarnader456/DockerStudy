# syntax=docker/dockerfile:1

FROM dhi.io/node:22-alpine3.23-dev@sha256:5a246642c318fa2e6cb32e5910b0d0936cd83605cc139b4e0218ab1d6011db10 AS builder
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .

FROM dhi.io/node:22-alpine3.23@sha256:6dd59a6e6d44eef9270a26e9790a4f1d11edbda206aa73305f8fca69837f3490
LABEL org.opencontainers.image.source="https://github.com/omarnader456/DockerStudy/tree/main/my-app"
ENV PATH=/app/node_modules/.bin:$PATH
COPY --from=builder --chown=node:node /usr/src/app /app
WORKDIR /app
CMD ["node", "index.js"]

