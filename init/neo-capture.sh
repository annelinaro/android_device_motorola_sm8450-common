#!/system/bin/sh
OUT=/metadata
CAP=$OUT/neo-v16-capture.txt
echo "neo v16 capture script started" >> $CAP
cap() {
    tag=$1
    out=$2
    shift 2
    "$@" > "$out" 2>/dev/null
    rc=$?
    bytes=$(stat -c %s "$out" 2>/dev/null)
    if [ -z "$bytes" ]; then bytes=-1; fi
    echo "$tag rc=$rc bytes=$bytes" >> $CAP
}
cap logcat $OUT/neo-v16-logcat.txt logcat -d -b all
cap logcat-crash $OUT/neo-v16-logcat-crash.txt logcat -d -b crash
cap getprop $OUT/neo-v16-props.txt getprop
cap ps $OUT/neo-v16-ps.txt ps -A
cap service-list $OUT/neo-v16-services.txt service list
cap dmesg $OUT/neo-v16-dmesg.txt dmesg
ls -l /data/tombstones > $OUT/neo-v16-tombstones.txt 2>/dev/null
echo "tombstones rc=$? bytes=$(stat -c %s $OUT/neo-v16-tombstones.txt 2>/dev/null)" >> $CAP
echo "neo v16 capture done" >> $CAP
