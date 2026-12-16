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

# Install the tested project's locked dependencies into the image venv
# (/opt/venv) without removing the pytest toolchain (--inexact).
# Security: a committed /app/uv.lock is mandatory. Without it the container
# would resolve version ranges from the network at every start and could run
# arbitrary sdist build code, so it stops with a clear error instead.
# --locked never rewrites /app/uv.lock, --no-build refuses sdists (wheels only,
# as the former pip --only-binary :all:), --no-install-project skips building
# the project itself (it is importable through PYTHONPATH=/app), so nothing is
# written into the /app mount.
if [ ! -f /app/uv.lock ]; then
    echo "ERROR: /app/uv.lock not found. Commit a lock file (uv lock) before running the pytest image." >&2
    exit 2
fi
extra=""
if grep -Eq '^[[:space:]]*pytest[[:space:]]*=' /app/pyproject.toml 2>/dev/null; then
    extra="--extra pytest"
fi
# shellcheck disable=SC2086
uv sync --active --inexact --quiet --locked --no-build --no-install-project --project /app ${extra} || exit $?

if [ -z "$@" ]; then
    files=$(find /app -name "*.py")
else
    files="$@"
fi

set -x
${cmd} ${config} ${files}
