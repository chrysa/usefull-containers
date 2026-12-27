# syntax=docker/dockerfile:1.4

FROM python:3.14-alpine

WORKDIR /app

ENV PATH=$PATH:/home/flask-db-migration/.local/bin

RUN set -x \
    && apk add --quiet --no-cache build-base bash \
    && rm -rf /var/cache/apk/* \
    && addgroup -S flask-db-migration \
    && adduser -D --system --shell /usr/bin/bash flask-db-migration flask-db-migration \
    && chown -R flask-db-migration:flask-db-migration /app

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    VIRTUAL_ENV=/opt/venv \
    PATH=/opt/venv/bin:$PATH

COPY pyproject.toml uv.lock /opt/env/

RUN uv sync --locked --no-build --no-install-project --project /opt/env

USER flask-db-migration

CMD ["alembic","-x","data=true","upgrade","head"]
