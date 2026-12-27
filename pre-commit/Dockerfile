# syntax=docker/dockerfile:1.4

FROM python:3.14-slim

COPY docker-entrypoint.sh /opt/docker-entrypoint.sh

ENV PYTHONPATH=/app \
    PATH=$PATH:/home/pre-commit/.local/bin

WORKDIR /app/

RUN set -x \
    && DEBIAN_FRONTEND=noninteractive apt-get update -qq \
    && DEBIAN_FRONTEND=noninteractive apt-get install -qq -o=Dpkg::Use-Pty=0 --no-install-recommends -y bash apt-transport-https ca-certificates curl gnupg2 software-properties-common python3-distutils \
    && useradd -ms /usr/bin/bash pre-commit \
    && apt-get update -qq \
    && apt-get install -qq -o=Dpkg::Use-Pty=0 --no-install-recommends -y git git-lfs jq curl vim \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* \
    && git lfs install

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_TOOL_BIN_DIR=/usr/local/bin

RUN uv tool install --no-build --python /usr/local/bin/python3 pre-commit==3.2.2 \
    && uv tool install --no-build --python /usr/local/bin/python3 docker-compose==1.29.2

USER pre-commit

RUN set -x \
    && git config --global core.filemode false

ENTRYPOINT ["/opt/docker-entrypoint.sh"]
