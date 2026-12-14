#!/bin/sh
source /mnt/SDCARD/System/usr/trimui/scripts/common_launcher.sh

# cwd is EMU_DIR
cd PPSSPP_2.0

# Perf. mode is detected from the label selected in the launcher menu
performance=$(grep -i "dowork 0x" "/tmp/log/messages" | tail -n 1 | grep -i "Perf.")
# PPSSPP 2.0 needs ~1.8 GHz for full speed on the A133P (4x A53); low clocks cause judder.
if [ -n "$performance" ]; then
    cpufreq.sh ondemand 7 8
else
    cpufreq.sh ondemand 5 7
fi

if [ -f "/tmp/cmd_to_run.sh" ] && ! grep -q "dowork 0x" "/tmp/cmd_to_run.sh"; then
    sed -i "1s|^|echo \"$performance\" > /tmp/log/messages\n|" "/tmp/cmd_to_run.sh"
fi

BACKEND="3 (VULKAN)"
case "$0" in *_gl.sh) BACKEND="0 (OPENGL)" ;; esac
config_file="/mnt/SDCARD/Emus/PSP/PPSSPP_2.0/.config/ppsspp/PSP/SYSTEM/ppsspp.ini"
sed -i "s/^GraphicsBackend = .*/GraphicsBackend = $BACKEND/" "$config_file"

# Statically linked SDL3 with the pvrfb driver (fbdev PowerVR); GL/Vulkan come from the device libs
HOME=$PWD ./PPSSPPSDL_TrimUI "$1"
