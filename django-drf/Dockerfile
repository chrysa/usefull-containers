# syntax=docker/dockerfile:1.4

FROM python:3.14-alpine

ARG TARGET_FOLDER=/app

COPY cmd.sh /scripts/cmd.sh
COPY setup.cfg /conf/setup.cfg

ENV PATH=${PATH}:/usr/bin/python:${TARGET_FOLDER} \
    PYTHONBREAKPOINT=ipdb.set_trace

WORKDIR ${TARGET_FOLDER}

RUN set -exo pipefail \
    && apk add --quiet --update --no-cache build-base linux-headers \
    && mkdir -p /var/log/uwsgi /socket \
    && find /scripts -name "*.sh" -exec chmod +x {} \;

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

EXPOSE 8000

CMD ["/scripts/cmd.sh"]

HEALTHCHECK --interval=30s --timeout=30s --retries=10 --start-period=10s \
    CMD ["sh", "-c", "[ -f /socket/drf-app.socket ] || exit 1"]
