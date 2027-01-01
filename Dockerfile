# Public deploy loader. Source lives in the private kearrz/Kearrify-App repo;
# Render injects service env vars as Docker build args, so GITHUB_TOKEN is
# available only in the discarded source stage.
FROM python:3.12-slim AS source

ARG GITHUB_TOKEN
ARG GITHUB_REPO=kearrz/Kearrify-App
ARG GITHUB_BRANCH=main

RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${GITHUB_BRANCH}" \
    "https://x-access-token:${GITHUB_TOKEN}@github.com/${GITHUB_REPO}.git" /src

FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

COPY --from=source /src/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY --from=source /src/backend ./backend
COPY --from=source /src/web ./web
COPY --from=source /src/version.json /src/desktop-update.json ./
COPY --from=source /src/Kearrify.apk /src/Kearrify-app-update.zip ./

EXPOSE 8080

CMD ["sh", "-c", "exec python3 backend/server.py --host 0.0.0.0 --port ${PORT:-8080}"]
