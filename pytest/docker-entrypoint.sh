#!/bin/sh

cmd="pytest"

if [ -f "/app/setup.cfg" ]; then
    config="--rcfile=/app/setup.cfg"
elif [ -f "/app/pytest.ini" ]; then
    config="--rcfile=/app/pytest.ini"
elif [ -f "/app/pyproject.toml" ]; then
    config="--rcfile=/app/pyproject.toml"
elif [ -f "/app/tox.ini" ]; then
    config="--rcfile=/app/tox.ini"
fi

# Install the tested project into the image venv (/opt/venv) without removing
# the pytest toolchain (--inexact). Uses the project's uv.lock when present.
extra=""
if grep -Eq '^[[:space:]]*pytest[[:space:]]*=' /app/pyproject.toml 2>/dev/null; then
    extra="--extra pytest"
fi
locked=""
if [ -f /app/uv.lock ]; then
    locked="--locked"
fi
# shellcheck disable=SC2086
uv sync --active --inexact --quiet --project /app ${locked} ${extra}

if [ -z "$@" ]; then
    files=$(find /app -name "*.py")
else
    files="$@"
fi

set -x
${cmd} ${config} ${files}
