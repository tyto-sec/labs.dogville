#!/bin/sh
# bestbuy entrypoint: mount the shared NFS export, then drop to www-data.
set -e

mkdir -p /srv/nfs-share

# Wait for the NFS server and mount the legacy backup share (NFSv4).
i=0
while ! timeout 10 mount -t nfs4 nfs:/ /srv/nfs-share 2>/dev/null; do
  i=$((i + 1))
  if [ "$i" -ge 30 ]; then
    echo "[bestbuy] aviso: nao foi possivel montar o NFS; seguindo sem ele."
    break
  fi
  sleep 2
done

exec gunicorn \
  --user www-data --group www-data \
  --bind 0.0.0.0:5001 \
  --workers 2 \
  --access-logfile - \
  app:app
