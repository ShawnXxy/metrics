# Overlay build: layer the plugin/query fixes onto the official stable image.
#
# Why not a full source build? Pointing a workflow at a fork forces
# `docker build` from this Dockerfile on every run. Building from source
# (apt + google-chrome + ruby + `npm ci`) takes ~25 min and intermittently
# hangs on the dpkg "Processing triggers for systemd" step on GitHub-hosted
# runners.
#
# Instead we start FROM the exact stable image that lowlighter/metrics@v3.34
# (a.k.a. @latest) already runs, and copy only the patched files over it.
# Plugin logic (*.mjs) and GraphQL queries (*.graphql) are read from
# source/plugins/** at runtime (see source/app/metrics/setup.mjs); `npm run
# build` only regenerates docs/tests, so no rebuild is required for these
# changes to take effect. Result: a ~1-2 min build with identical stable
# runtime behaviour, plus the achievements/activity/habits fixes.
FROM ghcr.io/lowlighter/metrics:v3.34

COPY source/plugins/activity/index.mjs                        /metrics/source/plugins/activity/index.mjs
COPY source/plugins/habits/index.mjs                          /metrics/source/plugins/habits/index.mjs
COPY source/plugins/achievements/queries/achievements.graphql /metrics/source/plugins/achievements/queries/achievements.graphql
COPY source/plugins/achievements/list/users.mjs               /metrics/source/plugins/achievements/list/users.mjs