# syntax=docker/dockerfile:1.4

FROM python:3.14-alpine

WORKDIR /app

COPY docker-entrypoint.sh /opt/docker-entrypoint.sh
COPY setup-default.cfg /opt/setup-default.cfg

ENV PATH=$PATH:/home/flake8/.local/bin

RUN set -x \
    && apk add --quiet --no-cache build-base bash \
    && rm -rf /var/cache/apk/* \
    && addgroup -S flake8 \
    && adduser -D --system --shell /usr/bin/bash flake8 flake8 \
    && chown -R flake8:flake8 /app \
    && chmod +x /opt/docker-entrypoint.sh

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_TOOL_BIN_DIR=/usr/local/bin

RUN uv tool install --no-build --python /usr/local/bin/python3 flake8==6.0.0 --with black==23.3.0 --with flake8-black==0.3.6 --with flake8-html==0.4.3 --with flake8-junit-report==2.1.0 --with flake8-mypy==17.8.0

USER flake8

ENTRYPOINT ["/opt/docker-entrypoint.sh"]
