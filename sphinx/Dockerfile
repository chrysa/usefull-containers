# syntax=docker/dockerfile:1.4

FROM python:3.14-alpine

ENV PYTHONPATH=/app

ENV PATH=$PATH:/home/sphinx/.local/bin

WORKDIR /app

RUN set -x \
    && apk add --quiet --no-cache openssl-dev gcc libffi-dev python3-dev musl-dev build-base bash \
    && addgroup -S sphinx \
    && adduser -D --system --shell /usr/bin/bash sphinx sphinx \
    && rm -rf /var/cache/apk/* \
    && chown -R sphinx:sphinx /app

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_PYTHON_DOWNLOADS=never \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_TOOL_BIN_DIR=/usr/local/bin

RUN uv tool install --no-build --python /usr/local/bin/python3 sphinx==6.1.3 --with graphviz==0.20.1 --with recommonmark==0.7.1 --with sphinx-rtd-theme==1.2.0

USER sphinx

CMD ["sphinx-build", "-b", "html", ".", "_build"]
