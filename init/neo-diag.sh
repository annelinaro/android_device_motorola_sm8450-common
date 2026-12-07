#!/system/bin/sh
/system/bin/grep -q " /metadata " /proc/mounts 2>/dev/null || /system/bin/mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
echo "neo v12 diag started" > /metadata/neo-v12-diag-started.txt 2>/dev/null
: > /metadata/neo-dmesg-full.txt 2>/dev/null
/system/bin/dmesg > /metadata/neo-dmesg-early.txt 2>/dev/null
i=0
while [ $i -lt 78 ]; do
    /system/bin/grep -q " /metadata " /proc/mounts 2>/dev/null || /system/bin/mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
    /system/bin/dmesg > /metadata/neo-dmesg.txt 2>/dev/null
    /system/bin/grep -E "processing action|SVC_EXEC" /metadata/neo-dmesg.txt >> /metadata/neo-init-actions.txt 2>/dev/null
    /system/bin/dmesg -c >> /metadata/neo-dmesg-full.txt 2>/dev/null
    /system/bin/getprop > /metadata/.neo-props.tmp 2>/dev/null && /system/bin/mv /metadata/.neo-props.tmp /metadata/neo-props.txt 2>/dev/null
    /system/bin/logcat -d -b all >> /metadata/neo-logcat.txt 2>> /metadata/neo-diag-err.txt
    /system/bin/logcat -g > /metadata/neo-logcat-g.txt 2>> /metadata/neo-diag-err.txt
    /system/bin/ps -A > /metadata/.neo-ps.tmp 2>/dev/null && /system/bin/mv /metadata/.neo-ps.tmp /metadata/neo-ps.txt 2>/dev/null
    /system/bin/service list >> /metadata/neo-services.txt 2>> /metadata/neo-diag-err.txt
    /system/bin/lshal > /metadata/neo-lshal.txt 2>> /metadata/neo-diag-err.txt
    for name in keystore2 keymint vold vdc init keymaster qseecomd hwservicemanager servicemanager gatekeeper apexd surfaceflinger adbd bootanim; do
        for pid in $(/system/bin/ps -A 2>/dev/null | /system/bin/grep -w "$name" | /system/bin/awk "{print \$2}"); do
            echo "== $name $pid ==" >> /metadata/neo-stacks.txt 2>/dev/null
            /system/bin/cat /proc/$pid/wchan >> /metadata/neo-stacks.txt 2>/dev/null
            echo >> /metadata/neo-stacks.txt 2>/dev/null
            /system/bin/cat /proc/$pid/task/*/stack >> /metadata/neo-stacks.txt 2>/dev/null
            echo "== $name $pid ==" >> /metadata/neo-syscalls.txt 2>/dev/null
            /system/bin/cat /proc/$pid/task/*/syscall >> /metadata/neo-syscalls.txt 2>/dev/null
        done
    done
    /system/bin/sync
    i=$((i + 1))
    if [ $i -lt 60 ]; then
        /system/bin/sleep 1
    else
        /system/bin/sleep 5
    fi
done
