#!/bin/sh
# Runs nginx and Vite (dev mode) in one container. Exits if either process dies, so compose can restart it.
# Needs APP_HOST (e.g. app.localhost); HOT_URL defaults to https://$APP_HOST.
cd /var/www || exit 1
: "${APP_HOST:?APP_HOST must be set}"
HOT_URL=${HOT_URL:-https://$APP_HOST}

nginx -g 'daemon off;' &
NGINX_PID=$!

# Vite listens on loopback only; nginx proxies Vite's paths to it so page and assets share one origin.
npx vite --cors --host 127.0.0.1 --port 5173 &
VITE_PID=$!

# The Laravel plugin writes http://127.0.0.1:5173 to public/hot and the fonts manifest on every (re)start,
# so keep rewriting them to the public origin whenever they revert.
(
  while true; do
    grep -qs 'http://127.0.0.1:5173' public/hot && echo "$HOT_URL" > public/hot
    grep -qs 'http://127.0.0.1:5173' public/fonts-manifest.dev.json && sed -i "s|http://127.0.0.1:5173|$HOT_URL|g" public/fonts-manifest.dev.json
    sleep 0.5
  done
) &
REWRITE_PID=$!

stop() { kill "$NGINX_PID" "$VITE_PID" "$REWRITE_PID" 2>/dev/null; }
trap 'stop; exit 0' TERM INT

# Exit when the first of nginx/Vite stops
while kill -0 "$NGINX_PID" 2>/dev/null && kill -0 "$VITE_PID" 2>/dev/null; do sleep 1; done
stop
exit 1
