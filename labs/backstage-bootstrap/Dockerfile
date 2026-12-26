FROM node:24-trixie-slim
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git \
        curl \
        ca-certificates \
        python3 \
        make \
        g++ \
       libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*

RUN npm install -g corepack && \
    corepack enable

ENV PYTHON=/usr/bin/python3

WORKDIR /workspace

CMD ["bash"]


