#!/usr/bin/env bash

# Theme switching script for Sway/Waybar
# Toggles between dark and light themes

THEME_FILE="$HOME/.config/theme"
WAYBAR_CONFIG_DIR="$HOME/.config/waybar"
SWAY_CONFIG_DIR="$HOME/.config/sway"

# Read current theme
if [ -f "$THEME_FILE" ]; then
  CURRENT_THEME=$(cat "$THEME_FILE")
else
  CURRENT_THEME="dark"
fi

# Toggle theme
if [ "$CURRENT_THEME" = "dark" ]; then
  NEW_THEME="light"
else
  NEW_THEME="dark"
fi

# Save new theme
echo "$NEW_THEME" > "$THEME_FILE"

# Switch Waybar CSS
if [ "$NEW_THEME" = "light" ]; then
  cp "$WAYBAR_CONFIG_DIR/style-light.css" "$WAYBAR_CONFIG_DIR/style.css"
else
  # Restore dark theme (assuming style.css is the dark theme)
  # We need to ensure dark theme CSS exists
  if [ -f "$WAYBAR_CONFIG_DIR/style-dark.css" ]; then
    cp "$WAYBAR_CONFIG_DIR/style-dark.css" "$WAYBAR_CONFIG_DIR/style.css"
  fi
fi

# Reload Waybar
killall waybar
waybar &

# Update Sway colors via IPC
if command -v swaymsg &> /dev/null; then
  if [ "$NEW_THEME" = "light" ]; then
    # Light theme colors
    swaymsg "client.focused #0078d4 #0078d4 #ffffff #0078d4 #0078d4"
    swaymsg "client.unfocused #e0e0e0 #e0e0e0 #2d2d2d #e0e0e0 #e0e0e0"
    swaymsg "client.focused_inactive #e0e0e0 #e0e0e0 #2d2d2d #e0e0e0 #e0e0e0"
    swaymsg "client.urgent #e53935 #e53935 #ffffff #e53935 #e53935"
  else
    # Dark theme colors
    swaymsg "client.focused #0078d4 #0078d4 #ffffff #0078d4 #0078d4"
    swaymsg "client.unfocused #2d2d2d #2d2d2d #808080 #2d2d2d #2d2d2d"
    swaymsg "client.focused_inactive #2d2d2d #2d2d2d #808080 #2d2d2d #2d2d2d"
    swaymsg "client.urgent #e53935 #e53935 #ffffff #e53935 #e53935"
  fi
fi

# Update wallpaper
if [ "$NEW_THEME" = "light" ]; then
  swaybg -c "#f5f5f5" &
else
  swaybg -c "#1e1e1e" &
fi

# Update Kitty terminal theme (if running)
if command -v kitty &> /dev/null; then
  # Send theme change command to kitty
  if [ "$NEW_THEME" = "light" ]; then
    kitty @ set-colors --all background=#f5f5f5 foreground=#2d2d2d
  else
    kitty @ set-colors --all background=#1e1e1e foreground=#d4d4d4
  fi
fi

# Notification
if command -v notify-send &> /dev/null; then
  notify-send "Theme Switched" "Changed to $NEW_THEME theme"
fi

