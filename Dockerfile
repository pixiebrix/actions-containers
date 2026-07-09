# PixieBrix container image for GitHub Actions E2E (webext-e2e + web-app-e2e).
#
# Slimmed to only the browsers our suites actually launch:
#   - webext-e2e:  the `chromium` and `msedge` channels
#   - web-app-e2e: bundled `chromium`
# The `chrome` channel is disabled (pixiebrix-source#2797) and firefox/webkit are
# unused by both suites. We therefore build on a plain Node base and install just
# those browsers, instead of the batteries-included mcr.microsoft.com/playwright
# image, which bakes firefox + webkit into its base layers and roughly doubles the
# image pull time on CI (see pixiebrix-source#9209).
#
# Node is pinned to the monorepo's version (package.json engines / .nvmrc). Node's
# official images are Debian-based (there is no Ubuntu `-noble` variant); Playwright
# supports Debian 12 (bookworm).
FROM node:24.18.0-bookworm

# Match the official Playwright image layout so Playwright resolves the browsers at
# runtime without re-downloading them. The monorepo workflow runs the container as
# `--user 1001`, so the installed browsers must be readable/executable by that uid.
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Keep the Playwright version in sync with the monorepo's @playwright/test pin.
# The release workflow derives the published image tag from this version string.
RUN npx --yes @playwright/test@1.57.0 install --with-deps chromium msedge msedge-beta && \
    chmod -R a+rX /ms-playwright && \
    rm -rf /var/lib/apt/lists/*

# Extra native deps used elsewhere in CI (xmlsec, etc.).
RUN apt-get update && \
    apt-get install -y libxmlsec1 libxmlsec1-dev libxml2 pkg-config lsb-release python3-pip && \
    rm -rf /var/lib/apt/lists/*

# The monorepo runs this container as `--user 1001`; create that user (mirrors the
# official image's `pwuser`) so $HOME and npm caches resolve to a writable path.
RUN groupadd --gid 1001 pwuser && \
    useradd --uid 1001 --gid 1001 --create-home --shell /bin/bash pwuser
USER 1001
