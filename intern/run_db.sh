#!/bin/sh
set -eu

if docker container inspect pg-csv >/dev/null 2>&1; then
docker rm -f pg-csv
fi

MSYS_NO_PATHCONV=1 docker run -d --name pg-csv \
--restart unless-stopped \
-p 5435:5432 \
-e POSTGRES_DB=baocao \
-e POSTGRES_USER=baocao \
-e POSTGRES_PASSWORD=csv2026 \
-v pgdata-csv:/var/lib/postgresql/data \
postgres:15-alpine

attempt=0
until docker exec pg-csv pg_isready -h 127.0.0.1 -U baocao -d baocao >/dev/null 2>&1; do
attempt=$((attempt + 1))
if [ "$attempt" -ge 60 ]; then
docker logs --tail 30 pg-csv
exit 1
fi
sleep 1
done
