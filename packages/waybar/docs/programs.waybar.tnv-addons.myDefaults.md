Applies personal defaults to `programs.waybar`. When enabled, it sets:

- `settings.mainBar`: the bottom bar on DP-1, HDMI-A-2 and HDMI-A-1, with the left, centre and right module lists.
- `style`: the stylesheet, with colours from the theme.
- Module settings, each in its own file and each applied only with this flag:
  - `bluetooth`: a connected-device count, with controller and device names in the tooltip. Clicking runs `rofi-bluetooth`.
  - `clock#calendar`: a year calendar with week numbers, shown in the tooltip. It moves one year per scroll step.
  - `clock`: the time in the timezones Asia/Tokyo, Etc/UTC, America/New_York, Europe/Paris and Asia/Manila.
  - `disk#home`, `disk#development`, `disk#documents` and `disk#root`: free space for `/home`, `/development`, `/documents` and `/`, refreshed every 60 seconds.
  - `memory`: used memory in GB, refreshed every 60 seconds. The tooltip shows used and total memory.
  - `network`: the Wi-Fi or Ethernet interface name. The tooltip shows the Ethernet IP address.
  - `pulseaudio`: the volume, with icons for the HDMI and Bluetooth outputs.
  - `sway/mode`: the current sway mode name.
  - `sway/workspaces`: an icon per workspace, shown on all outputs, with scrolling disabled.
