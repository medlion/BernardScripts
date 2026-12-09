#!/bin/sh
# Runs Octane (FrankenPHP) and Vite (dev mode) in one container. Exits if either dies, so compose can restart it.
# Needs APP_HOST (e.g. app.localhost). Vite is reached on its own port: HAProxy routes https://$APP_HOST:5173 to it.
cd /app || exit 1
: "${APP_HOST:?APP_HOST must be set}"
HOT_URL=${HOT_URL:-https://$APP_HOST:5173}

# Source is bind-mounted, so drop any cached config/routes left by production-style runs
php artisan config:clear >/dev/null 2>&1
php artisan route:clear >/dev/null 2>&1

php artisan octane:frankenphp --host=0.0.0.0 --port=80 --admin-port=2019 --watch &
OCTANE_PID=$!

# Vite listens on all interfaces so HAProxy can reach it over the proxy network
npx vp dev --cors --host 0.0.0.0 --port 5173 &
VITE_PID=$!

# The Laravel plugin writes its own http:// address to public/hot (and the fonts manifest) on every (re)start,
# so keep rewriting it to the public origin whenever it reverts.
(
  while true; do
    grep -qs '^http://' public/hot && echo "$HOT_URL" > public/hot
    grep -qs 'http://[^"/]*:5173' public/fonts-manifest.dev.json && sed -i "s|http://[^\"/]*:5173|$HOT_URL|g" public/fonts-manifest.dev.json
    sleep 0.5
  done
) &
REWRITE_PID=$!

stop() { kill "$OCTANE_PID" "$VITE_PID" "$REWRITE_PID" 2>/dev/null; }
trap 'stop; exit 0' TERM INT

# Exit when the first of Octane/Vite stops
while kill -0 "$OCTANE_PID" 2>/dev/null && kill -0 "$VITE_PID" 2>/dev/null; do sleep 1; done
stop
exit 1
