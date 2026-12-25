FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends nfs-kernel-server nfs-common rpcbind \
 && rm -rf /var/lib/apt/lists/*

COPY app/nfs/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 2049/tcp 2049/udp
ENTRYPOINT ["/entrypoint.sh"]
