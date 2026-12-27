# syntax=docker/dockerfile:1.4

FROM python:3.14-alpine

COPY docker-entrypoint.sh /opt/docker-entrypoint.sh
COPY setup-default.cfg /opt/setup-default.cfg

ENV PATH=$PATH:/home/mypy/.local/bin \
    MYPYPATH=/app

WORKDIR /app

RUN set -x \
    && apk add --quiet --no-cache build-base bash \
    && rm -rf /var/cache/apk/* \
    && addgroup -S mypy \
    && adduser -D --system --shell /usr/bin/bash mypy mypy \
    && chown -R mypy:mypy /app \
    && chmod +x /opt/docker-entrypoint.sh

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_TOOL_BIN_DIR=/usr/local/bin

RUN uv tool install --no-build --python /usr/local/bin/python3 mypy==1.2.0 --with junit-xml==1.9

USER mypy

ENTRYPOINT ["/opt/docker-entrypoint.sh"]
