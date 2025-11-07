#!/system/bin/sh
BASE_DATA=/data/adb/fastcharge
LOG_DIR=/storage/emulated/0/FastCharging
mkdir -p "$BASE_DATA" "$LOG_DIR"
CFG="$BASE_DATA/fastcharge.conf"
if [ ! -f "$CFG" ]; then
  cat > "$CFG" <<'EOC'
INPUT_UA=3500000
CHARGE_UA=3500000
EOC
fi
chmod 600 "$CFG"
exit 0
