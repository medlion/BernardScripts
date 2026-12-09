# Dev image: the production FrankenPHP app image plus Node, so Vite (dev mode) runs in the same container.
# Requires <PROJECT>:app to be built first (docker buildx bake).
FROM <PROJECT>:app

# Only the node binary and npm are copied: overlaying all of /usr/local would replace PHP and frankenphp.
# node:22-bookworm matches the Node version the production asset build uses.
COPY --from=node:22-bookworm /usr/local/bin/node /usr/local/bin/node
COPY --from=node:22-bookworm /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# The source is bind-mounted at /app by live/compose.override.yaml
WORKDIR /app

# Replaces the production entrypoint (migrate and config/route caching would hide code changes in dev)
COPY live/frontend-dev-entrypoint.sh /usr/local/bin/frontend-dev-entrypoint.sh
RUN chmod +x /usr/local/bin/frontend-dev-entrypoint.sh

EXPOSE 80 5173
ENTRYPOINT ["/usr/local/bin/frontend-dev-entrypoint.sh"]
