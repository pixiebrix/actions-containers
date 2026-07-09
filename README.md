# PixieBrix Containers for GitHub Actions

## Usage

```yml
jobs:
  tests:
    runs-on: ubuntu-latest
    container:
      # Docs: https://playwright.dev/docs/ci#via-containers
      # Version must match Playwright version in package.json
      # Update the dockerfile and wait for the build in https://github.com/pixiebrix/actions-containers/blob/main/Dockerfile
      image: ghcr.io/pixiebrix/actions-containers:1.53.1
      options: --user 1001
```

## Browsers

The image installs only the browsers the monorepo's E2E suites launch: bundled
`chromium` plus the `msedge`/`msedge-beta` channels. Firefox and WebKit are
deliberately omitted (unused), and the `chrome` channel is disabled in the
monorepo (pixiebrix-source#2797). It is built on the official Node image rather
than `mcr.microsoft.com/playwright` to avoid pulling the firefox/webkit layers on
every CI job (see pixiebrix-source#9209).

## Updates

The browsers are automatically updated every 3 days. Playwright must be updated manually because the version must match:

1. This repo: Update the `@playwright/test@<version>` pin in the Dockerfile
    - the published image tag is derived from that version; a new tag will be created, and the old one keeps working but won't receive browser updates
3. Monorepo: Update the version both in package.json and in the workflow

## Documentation

- https://github.com/pixiebrix/pixiebrix-source/issues/2629
- https://playwright.dev/docs/ci#via-containers
