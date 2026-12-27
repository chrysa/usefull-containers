# syntax=docker/dockerfile:1.4

FROM  python:3.14-alpine

ENV PATH=$PATH:/home/reorder-python-imports/.local/bin \
    GIT_DISCOVERY_ACROSS_FILESYSTEM=true

RUN set -x \
    && apk add --quiet --no-cache build-base bash git \
    && rm -rf /var/cache/apk/*set -x

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_TOOL_BIN_DIR=/usr/local/bin

RUN uv tool install --no-build --python /usr/local/bin/python3 reorder-python-imports==3.9.0

COPY docker-entrypoint.sh /opt/docker-entrypoint.sh

RUN set -x \
    && chmod +x /opt/docker-entrypoint.sh

SHELL ["/bin/bash"]

WORKDIR /app

ENTRYPOINT ["/opt/docker-entrypoint.sh"]
