# kearrify-deploy

Public deploy loader for the Kearrify hosted backend.

The actual source, APK, update payload and `cloud-data/social.json` live in the
private repo `kearrz/Kearrify-App`. Render builds from this public repo because
it can fetch public repositories without a GitHub App installation; the
Dockerfile clones the private repo during the discarded build stage using the
`GITHUB_TOKEN` build arg that Render injects from the service env.

Render service: `kearrify-server` (`https://kearrify-server.onrender.com`).
