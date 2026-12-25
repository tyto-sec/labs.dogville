#!/bin/sh
# NFS server legado do web01. Exporta /srv/nfs/share com no_root_squash
# (configuração antiga que ninguém corrigiu). Usa NFSv4 (somente porta 2049).
#
# Importante: ao receber SIGTERM (docker stop / compose down), precisamos
# parar o nfsd e desmontar o rpc_pipefs ANTES de sair. Caso contrário o
# namespace de mounts fica preso e o container não termina.
set -e

mkdir -p /srv/nfs/share
if [ -z "$(ls -A /srv/nfs/share 2>/dev/null)" ]; then
  cp -a /seed/. /srv/nfs/share/ 2>/dev/null || true
fi
chmod -R a+rX /srv/nfs/share 2>/dev/null || true

cat > /etc/exports <<'EOF'
/srv/nfs/share *(rw,sync,no_root_squash,no_subtree_check,insecure,fsid=0)
EOF

mkdir -p /var/lib/nfs/rpc_pipefs /var/lib/nfs/v4recovery /run/sendsigs.omit.d
mount -t rpc_pipefs sunrpc /var/lib/nfs/rpc_pipefs 2>/dev/null || true
modprobe nfsd 2>/dev/null || true

# rpcbind é necessário para o rpc.nfsd configurar os sockets do kernel.
# Ele escuta apenas dentro da rede do container (a porta 111 não é publicada);
# os clientes usam NFSv4 direto na porta 2049.
rpcbind -w 2>/dev/null || true

exportfs -r
rpc.idmapd 2>/dev/null || true
rpc.statd 2>/dev/null || true
rpc.nfsd 8 || true
rpc.mountd --port 20048 2>/dev/null || true

echo "[nfs] export pronto:"
exportfs -v || true

cleanup() {
  echo "[nfs] encerrando..."
  rpc.nfsd 0 2>/dev/null || true
  exportfs -ua 2>/dev/null || true
  umount -l /var/lib/nfs/rpc_pipefs 2>/dev/null || true
  exit 0
}
trap cleanup TERM INT

# Mantém o shell como PID 1 para capturar o SIGTERM e limpar antes de sair.
while true; do
  sleep 1
done
