#!/bin/sh
# Prefer the active default-route connection; show its Wi-Fi name or wired status.
iface=$(ip route show default 2>/dev/null | awk 'NR == 1 {print $5}')
[ -n "$iface" ] || { echo Offline; exit; }
type=$(nmcli -g GENERAL.TYPE device show "$iface" 2>/dev/null)
case "$type" in
  wifi) ssid=$(nmcli -g GENERAL.CONNECTION device show "$iface" 2>/dev/null); [ -n "$ssid" ] && [ "$ssid" != "--" ] && printf 'Wi-Fi %s\n' "$ssid" || echo Wi-Fi ;;
  ethernet) echo Wired ;;
  *) printf '%s\n' "$iface" ;;
esac
