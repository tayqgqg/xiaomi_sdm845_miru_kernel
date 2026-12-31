#!/system/bin/sh

#Uclamp tuning
sysctl -w kernel.sched_util_clamp_min_rt_default=96
sysctl -w kernel.sched_util_clamp_min=128

#top-app
echo max > /dev/cpuctl/top-app/cpu.uclamp.max
echo 20  > /dev/cpuctl/top-app/cpu.uclamp.min
echo 1   > /dev/cpuctl/top-app/cpu.uclamp.boosted
echo 1   > /dev/cpuctl/top-app/cpu.uclamp.latency_sensitive

#foreground
echo max > /dev/cpuctl/foreground/cpu.uclamp.max
echo 20 > /dev/cpuctl/foreground/cpu.uclamp.min
echo 0  > /dev/cpuctl/foreground/cpu.uclamp.boosted
echo 0  > /dev/cpuctl/foreground/cpu.uclamp.latency_sensitive

#background
echo max > /dev/cpuctl/background/cpu.uclamp.max
echo 20  > /dev/cpuctl/background/cpu.uclamp.min
echo 0   > /dev/cpuctl/background/cpu.uclamp.boosted
echo 0   > /dev/cpuctl/background/cpu.uclamp.latency_sensitive

#system-background
echo 50 > /dev/cpuctl/system-background/cpu.uclamp.max
echo 10 > /dev/cpuctl/system-background/cpu.uclamp.min
echo 0  > /dev/cpuctl/system-background/cpu.uclamp.boosted
echo 0  > /dev/cpuctl/system-background/cpu.uclamp.latency_sensitive
