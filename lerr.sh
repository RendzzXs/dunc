set -e

echo "[1/5] Backup konfigurasi..."
BACKUP="/root/nginx-recovery-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
cp -a /etc/nginx "$BACKUP/"

echo "[2/5] Validasi konfigurasi..."
nginx -t

echo "[3/5] Graceful stop Nginx manual..."
nginx -s quit || {
  echo "Gagal mengirim perintah graceful stop."
  echo "Berhenti di sini, jangan lanjutkan."
  exit 1
}

echo "[4/5] Tunggu proses lama berhenti..."
for i in $(seq 1 15); do
  if ! pgrep -x nginx >/dev/null; then
    break
  fi
  sleep 1
done

if pgrep -x nginx >/dev/null; then
  echo "Nginx lama masih berjalan. Tidak menjalankan instance baru."
  exit 1
fi

echo "[5/5] Start melalui systemd..."
systemctl reset-failed nginx
systemctl start nginx
systemctl enable nginx

echo
systemctl status nginx --no-pager
ss -lntp | grep -E ':(80|443)\b'
