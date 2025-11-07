#!/system/bin/sh
BASE_DATA=/data/adb/fastcharge
CFG=$BASE_DATA/fastcharge.conf
LOG=/storage/emulated/0/FastCharging/logs.txt

log() {
  mkdir -p "$(dirname "$LOG")"
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG" 2>/dev/null || true
}

find_bat_dir() {
  for p in /sys/class/power_supply/*; do
    [ -d "$p" ] && echo "$p" && return 0
  done
  return 1
}

BAT_DIR=$(find_bat_dir)
[ -z "$BAT_DIR" ] && log "No battery dir found" && exit 0

. "$CFG"
INPUT_UA=${INPUT_UA:-3500000}
CHARGE_UA=${CHARGE_UA:-3500000}

TEMP_NODE1="$BAT_DIR/temp"
TEMP_NODE2="/sys/class/thermal/thermal_zone0/temp"
BAT_TEMP_C=0
if [ -f "$TEMP_NODE1" ]; then
  t=$(cat "$TEMP_NODE1" 2>/dev/null || echo 0)
  if [ "$t" -ge 100 ]; then BAT_TEMP_C=$(expr $t / 10); else BAT_TEMP_C=$t; fi
elif [ -f "$TEMP_NODE2" ]; then
  t=$(cat "$TEMP_NODE2" 2>/dev/null || echo 0)
  if [ "$t" -ge 1000 ]; then BAT_TEMP_C=$(expr $t / 1000); else BAT_TEMP_C=$t; fi
fi

if [ "$BAT_TEMP_C" -ge 45 ]; then
  log "Temperature $BAT_TEMP_C C too high, skipping fast charge apply"
  exit 0
fi

apply_node() {
  node="$1"; val="$2"
  if [ -w "$BAT_DIR/$node" ]; then
    echo "$val" > "$BAT_DIR/$node" 2>/dev/null && log "Applied $node=$val"
  fi
}

apply_node input_current_max $INPUT_UA
apply_node charge_current $CHARGE_UA
apply_node constant_charge_current $CHARGE_UA
[ -w "$BAT_DIR/fast_charge" ] && echo 1 > "$BAT_DIR/fast_charge" 2>/dev/null && log "Enabled fast_charge"
[ -w "$BAT_DIR/charge_type" ] && echo Fast > "$BAT_DIR/charge_type" 2>/dev/null && log "Set charge_type Fast"

log "33W FastCharge applied successfully (input=${INPUT_UA}, charge=${CHARGE_UA}, temp=${BAT_TEMP_C}C)"
exit 0
