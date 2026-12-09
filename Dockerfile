FROM ghcr.io/astral-sh/uv:python3.13-alpine

# timezone:
ENV TZ=Europe/London
# Enable bytecode compilation
ENV UV_COMPILE_BYTECODE=1
# Copy from the cache instead of linking since it's a mounted volume
ENV UV_LINK_MODE=copy

######### MAIN FILES ##########
WORKDIR /main
COPY app app
COPY pyproject.toml pyproject.toml
COPY uv.lock uv.lock
###############################

# Install the project's dependencies using the lockfile and settings
RUN uv sync --no-dev
# Place executables in the environment at the front of the path
ENV PATH="/main/.venv/bin:$PATH"

ENTRYPOINT [ \
    "granian", \
    "--interface", "wsgi", \
    "--factory", "app:create_app", \
    "--host", "0.0.0.0", \
    "--port", "8000", \
    "--workers", "1", \
    "--backpressure", "2", \
    "--no-ws", \
    "--respawn-failed-workers", \
    "--workers-kill-timeout", "30s", \
    "--static-path-route", "/css", "--static-path-mount", "/main/app/static/css", \
    "--static-path-route", "/img", "--static-path-mount", "/main/app/static/img", \
    "--static-path-route", "/favicons", "--static-path-mount", "/main/app/static/favicons", \
    "--static-path-route", "/emoji_icons", "--static-path-mount", "/main/app/static/emoji_icons", \
    "--static-path-expires", "7d" \
    ]
