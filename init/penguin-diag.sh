#! /vendor/bin/sh
grep -q " /metadata " /proc/mounts 2>/dev/null || mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
dmesg > /metadata/penguin-dmesg-early.txt 2>/dev/null
i=0
while [ $i -lt 30 ]; do
    grep -q " /metadata " /proc/mounts 2>/dev/null || mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
    dmesg > /metadata/penguin-dmesg.txt 2>/dev/null
    grep -E "processing action|SVC_EXEC" /metadata/penguin-dmesg.txt >> /metadata/penguin-init-actions.txt 2>/dev/null
    dmesg -c >> /metadata/penguin-dmesg-full.txt 2>/dev/null
    getprop > /metadata/penguin-props.txt 2>/dev/null
    logcat -d -b all >> /metadata/penguin-logcat.txt 2>/dev/null
    ps -A > /metadata/penguin-ps.txt 2>/dev/null
    service list > /metadata/penguin-services.txt 2>/dev/null
    for name in keystore2 keymint vold vdc init; do
        for pid in $(ps -A 2>/dev/null | grep -w "$name" | awk '{print $2}'); do
            echo "== $name $pid ==" >> /metadata/penguin-stacks.txt 2>/dev/null
            cat /proc/$pid/wchan >> /metadata/penguin-stacks.txt 2>/dev/null
            echo >> /metadata/penguin-stacks.txt 2>/dev/null
            cat /proc/$pid/task/*/stack >> /metadata/penguin-stacks.txt 2>/dev/null
        done
    done
    sync
    i=$((i + 1))
    sleep 5
done
