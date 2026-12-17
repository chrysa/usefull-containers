# syntax=docker/dockerfile:1.4

FROM python:3.14-slim AS base

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONPATH=/app \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=7891

WORKDIR /app

COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

RUN set -x \
    && addgroup --system platform \
    && adduser --system --shell /bin/sh --ingroup platform platform \
    && chown -R platform:platform /app

# ── deps ──────────────────────────────────────────────────────────────────────

FROM base AS deps

COPY requirements.txt /tmp/requirements.txt

RUN uv pip install --system --only-binary :all: --quiet --no-cache -r /tmp/requirements.txt

# ── runtime ───────────────────────────────────────────────────────────────────

FROM deps AS runtime

COPY --chown=platform:platform --chmod=0555 . /app

USER platform

EXPOSE 7891

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/${PORT} && printf 'GET /health HTTP/1.0\\r\\nHost: localhost\\r\\n\\r\\n' >&3 && head -n1 <&3 | grep -q ' 200 '"]

CMD ["python3", "main.py"]
