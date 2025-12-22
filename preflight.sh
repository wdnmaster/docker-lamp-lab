#!/usr/bin/env bash
set -euo pipefail

echo "== Preflight checks =="

echo "\n1) Environment Check: docker compose ps"
docker compose ps || true

echo "\n2) Network Check: app-network"
NETID=$(docker network ls --filter name=app-network -q | head -n1 || true)
if [ -n "$NETID" ]; then
  docker network inspect "$NETID" --format 'Name: {{.Name}}\nContainers:\n{{range $k,$v := .Containers}}  {{$k}} -> {{$v.Name}} ({{$v.EndpointID}})\n{{end}}'
else
  echo "app-network: not found"
fi

echo "\n3) Connectivity Check: http://localhost:8080"
TMP_PAGE=/tmp/preflight_page.html
if curl -sS --max-time 5 http://localhost:8080 -o "$TMP_PAGE"; then
  echo "HTTP fetch: OK"
  echo "Searching for expected content..."
  if grep -qiE "Margaret|Docker Lab Success|Successfully connected" "$TMP_PAGE"; then
    echo "Expected content found:" 
    grep -niE "Margaret|Docker Lab Success|Successfully connected" "$TMP_PAGE" || true
  else
    echo "Expected content NOT found in page."
  fi
else
  echo "HTTP fetch failed (page may be down)."
fi

echo "\n4) Log Check: (last 200 lines)"
echo "If the page is blank or shows an error, run: docker compose logs -f"
docker compose logs --tail 200

echo "\nPreflight complete."
