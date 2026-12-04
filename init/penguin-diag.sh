#! /vendor/bin/sh
grep -q " /metadata " /proc/mounts 2>/dev/null || mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
: > /metadata/penguin-dmesg-full.txt 2>/dev/null
dmesg > /metadata/penguin-dmesg-early.txt 2>/dev/null
i=0
while [ $i -lt 78 ]; do
    grep -q " /metadata " /proc/mounts 2>/dev/null || mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
    dmesg > /metadata/penguin-dmesg.txt 2>/dev/null
    grep -E "processing action|SVC_EXEC" /metadata/penguin-dmesg.txt >> /metadata/penguin-init-actions.txt 2>/dev/null
    dmesg -c >> /metadata/penguin-dmesg-full.txt 2>/dev/null
    /system/bin/getprop > /metadata/.penguin-props.tmp 2>/dev/null && mv /metadata/.penguin-props.tmp /metadata/penguin-props.txt 2>/dev/null
    /system/bin/logcat -d -b all >> /metadata/penguin-logcat.txt 2>> /metadata/penguin-diag-err.txt
    /system/bin/logcat -g > /metadata/penguin-logcat-g.txt 2>> /metadata/penguin-diag-err.txt
    /system/bin/ps -A > /metadata/.penguin-ps.tmp 2>/dev/null && mv /metadata/.penguin-ps.tmp /metadata/penguin-ps.txt 2>/dev/null
    /system/bin/service list >> /metadata/penguin-services.txt 2>> /metadata/penguin-diag-err.txt
    /system/bin/lshal > /metadata/penguin-lshal.txt 2>> /metadata/penguin-diag-err.txt
    for name in keystore2 keymint vold vdc init keymaster qseecomd hwservicemanager servicemanager gatekeeper apexd; do
        for pid in $(/system/bin/ps -A 2>/dev/null | grep -w "$name" | awk "{print \$2}"); do
            echo "== $name $pid ==" >> /metadata/penguin-stacks.txt 2>/dev/null
            cat /proc/$pid/wchan >> /metadata/penguin-stacks.txt 2>/dev/null
            echo >> /metadata/penguin-stacks.txt 2>/dev/null
            cat /proc/$pid/task/*/stack >> /metadata/penguin-stacks.txt 2>/dev/null
            echo "== $name $pid ==" >> /metadata/penguin-syscalls.txt 2>/dev/null
            cat /proc/$pid/task/*/syscall >> /metadata/penguin-syscalls.txt 2>/dev/null
        done
    done
    sync
    i=$((i + 1))
    if [ $i -lt 60 ]; then
        sleep 1
    else
        sleep 5
    fi
done
