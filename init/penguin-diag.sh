#! /vendor/bin/sh
i=0
while [ $i -lt 30 ]; do
    grep -q " /metadata " /proc/mounts 2>/dev/null || mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
    dmesg > /metadata/penguin-dmesg.txt 2>/dev/null
    getprop > /metadata/penguin-props.txt 2>/dev/null
    logcat -d -b all > /metadata/penguin-logcat.txt 2>/dev/null
    ps -A > /metadata/penguin-ps.txt 2>/dev/null
    sync
    i=$((i + 1))
    sleep 5
done
