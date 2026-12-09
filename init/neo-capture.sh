#!/system/bin/sh
OUT=/metadata
CAP=$OUT/neo-v23-capture.txt
echo "neo v22 capture script started" >> $CAP
echo "disk: $(df /metadata 2>/dev/null | tail -n 1)" >> $CAP
avail_kb=$(df /metadata 2>/dev/null | tail -n 1 | awk '{print $4}')
if [ -n "$avail_kb" ] && [ "$avail_kb" -lt 5120 ]; then echo "WARNING: /metadata low space: ${avail_kb}KB free, capture may fail" >> $CAP; fi
cap() {
    tag=$1
    out=$2
    shift 2
    "$@" > "$out" 2>/dev/null
    rc=$?
    bytes=$(stat -c %s "$out" 2>/dev/null)
    if [ -z "$bytes" ]; then bytes=-1; fi
    if [ "$bytes" = "0" ]; then echo "$tag rc=$rc bytes=0 EMPTY" >> $CAP; else echo "$tag rc=$rc bytes=$bytes" >> $CAP; fi
}
cap getprop $OUT/neo-v23-props.txt getprop
cap ps $OUT/neo-v23-ps.txt ps -A
cap service-list $OUT/neo-v23-services.txt service list
cap dmesg $OUT/neo-v23-dmesg.txt dmesg
ls -l /data/tombstones > $OUT/neo-v23-tombstones.txt 2>/dev/null
echo "tombstones rc=$? bytes=$(stat -c %s $OUT/neo-v23-tombstones.txt 2>/dev/null)" >> $CAP
cap logcat-crash $OUT/neo-v23-logcat-crash.txt logcat -d -b crash
avail_kb=$(df /metadata 2>/dev/null | tail -n 1 | awk '{print $4}')
if [ -n "$avail_kb" ] && [ "$avail_kb" -gt 1024 ]; then
  logcat -d -b all 2>/dev/null | tail -c 2097152 > $OUT/neo-v23-logcat.txt 2>/dev/null
  echo "logcat rc=$? bytes=$(stat -c %s $OUT/neo-v23-logcat.txt 2>/dev/null)" >> $CAP
else
  echo "logcat skipped: only ${avail_kb}KB free, need 1024KB" >> $CAP
fi
echo "neo v22 capture done" >> $CAP
