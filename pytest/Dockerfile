# syntax=docker/dockerfile:1.4

FROM  python:3.14-alpine

COPY docker-entrypoint.sh /opt/docker-entrypoint.sh

ENV PYTHONPATH=/app \
    PATH=$PATH:/home/pytest/.local/bin

WORKDIR /app

RUN set -x \
    && apk add --quiet --no-cache openssl-dev gcc libffi-dev python3-dev musl-dev build-base bash \
    && addgroup -S pytest \
    && adduser -D --system --shell /usr/bin/bash pytest pytest \
    && rm -rf /var/cache/apk/* \
    && chown -R pytest:pytest /app \
    && chmod +x /opt/docker-entrypoint.sh

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    VIRTUAL_ENV=/opt/venv \
    PATH=/opt/venv/bin:$PATH

COPY pyproject.toml uv.lock /opt/env/

RUN uv sync --locked --no-build --no-install-project --project /opt/env \
    && chown -R pytest:pytest /opt/venv

USER pytest

ENTRYPOINT ["/opt/docker-entrypoint.sh"]
