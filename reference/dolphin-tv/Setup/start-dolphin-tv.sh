#!/bin/bash

set -u

tv_output="HDMI-1"
tv_audio_sink="alsa_output.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__HDMI1__sink"
lock_file="/tmp/devin-dolphin-tv.lock"
setup_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tools_dir=$(cd -- "${setup_dir}/../Tools" && pwd)

focus_existing_dolphin() {
  local window_id
  window_id=$(xwininfo -root -tree 2>/dev/null |
    awk '/"Dolphin [0-9]/{print $1; exit}')
  if [[ ${window_id:-} =~ ^0x[0-9a-fA-F]+$ ]]; then
    "${tools_dir}/focus_x11_window" "${window_id}"
  fi
}

# Prevent repeated panel clicks from starting multiple Dolphin instances.
exec 9>"${lock_file}"
if ! flock -n 9; then
  focus_existing_dolphin
  exit 0
fi

# Route only Dolphin to the Sony TV. Keep the desktop default on the laptop.
if pactl list short sinks 2>/dev/null |
  awk -v sink="${tv_audio_sink}" '$2 == sink {found = 1} END {exit !found}'; then
  export PULSE_SINK="${tv_audio_sink}"
fi

# Ask the TV for its low-latency game processing path without changing layout.
if xrandr --query | grep -q "^${tv_output} connected"; then
  xrandr --output "${tv_output}" --set "content type" Game --set audio on 2>/dev/null || true
fi

# Do not pin Dolphin to a monitor. Window placement stays under normal XFCE
# control, while audio remains routed independently to the TV.
exec taskset -c 0-11 flatpak run org.DolphinEmu.dolphin-emu
