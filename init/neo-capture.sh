#!/system/bin/sh
OUT=/metadata
CAP=$OUT/neo-v18-capture.txt
BOOTID=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null)
LOCKDIR=$OUT/neo-capture-$BOOTID.lock
if ! mkdir "$LOCKDIR" 2>/dev/null; then
    echo "neo v18 capture already running for boot $BOOTID, exiting" >> $CAP
    exit 0
fi
echo "neo v18 capture script started" >> $CAP
cap() {
    tag=$1
    out=$2
    shift 2
    tmp="$out.tmp.$$"
    "$@" > "$tmp" 2>/dev/null
    rc=$?
    bytes=$(stat -c %s "$tmp" 2>/dev/null)
    if [ -z "$bytes" ]; then bytes=-1; fi
    mv "$tmp" "$out" 2>/dev/null
    echo "$tag rc=$rc bytes=$bytes" >> $CAP
}
cap logcat $OUT/neo-v18-logcat.txt logcat -d -b all
cap logcat-crash $OUT/neo-v18-logcat-crash.txt logcat -d -b crash
cap getprop $OUT/neo-v18-props.txt getprop
cap ps $OUT/neo-v18-ps.txt ps -A
cap service-list $OUT/neo-v18-services.txt service list
cap dmesg $OUT/neo-v18-dmesg.txt dmesg
tmp="$OUT/neo-v18-tombstones.txt.tmp.$$"
ls -l /data/tombstones > "$tmp" 2>/dev/null
rc=$?
bytes=$(stat -c %s "$tmp" 2>/dev/null)
if [ -z "$bytes" ]; then bytes=-1; fi
mv "$tmp" $OUT/neo-v18-tombstones.txt 2>/dev/null
echo "tombstones rc=$rc bytes=$bytes" >> $CAP
rmdir "$LOCKDIR" 2>/dev/null
echo "neo v18 capture done" >> $CAP
