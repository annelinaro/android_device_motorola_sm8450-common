#!/system/bin/sh
OUT=/metadata
CAP=$OUT/neo-v17-capture.txt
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
cap logcat $OUT/neo-v17-logcat.txt logcat -d -b all
cap logcat-crash $OUT/neo-v17-logcat-crash.txt logcat -d -b crash
cap getprop $OUT/neo-v17-props.txt getprop
cap ps $OUT/neo-v17-ps.txt ps -A
cap service-list $OUT/neo-v17-services.txt service list
cap dmesg $OUT/neo-v17-dmesg.txt dmesg
ls -l /data/tombstones > $OUT/neo-v17-tombstones.txt 2>/dev/null
echo "tombstones rc=$? bytes=$(stat -c %s $OUT/neo-v17-tombstones.txt 2>/dev/null)" >> $CAP
echo "neo v16 capture done" >> $CAP
