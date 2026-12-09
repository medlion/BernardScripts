# Dev frontend: the production nginx frontend image plus Node, so Vite (dev mode) runs in the same container.
# Requires <PROJECT>:frontend to be built first (docker buildx bake).
FROM <PROJECT>:frontend

# Node + npm from Alpine's repositories (version follows the Alpine release of the base image)
RUN apk add --no-cache nodejs npm

# Vite needs package.json, resources/ and node_modules, so run from the source root.
# The source is bind-mounted at /var/www by live/compose.override.yaml.
WORKDIR /var/www

# Starts nginx and Vite together
COPY live/frontend-dev-entrypoint.sh /usr/local/bin/frontend-dev-entrypoint.sh
RUN chmod +x /usr/local/bin/frontend-dev-entrypoint.sh

EXPOSE 80
CMD ["/usr/local/bin/frontend-dev-entrypoint.sh"]
