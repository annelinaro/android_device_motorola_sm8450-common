#!/system/bin/sh
OUT=/metadata
CAP=$OUT/neo-v19-capture.txt
echo "neo v19 capture script started" >> $CAP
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
cap logcat $OUT/neo-v19-logcat.txt logcat -d -b all
cap logcat-crash $OUT/neo-v19-logcat-crash.txt logcat -d -b crash
cap getprop $OUT/neo-v19-props.txt getprop
cap ps $OUT/neo-v19-ps.txt ps -A
cap service-list $OUT/neo-v19-services.txt service list
cap dmesg $OUT/neo-v19-dmesg.txt dmesg
ls -l /data/tombstones > $OUT/neo-v19-tombstones.txt 2>/dev/null
echo "tombstones rc=$? bytes=$(stat -c %s $OUT/neo-v19-tombstones.txt 2>/dev/null)" >> $CAP
echo "neo v19 capture done" >> $CAP
