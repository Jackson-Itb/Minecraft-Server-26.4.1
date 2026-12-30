#!/bin/bash
# Graceful stop with 30s warning via screen (if using screen) or just stop command
# Prefer systemctl stop if using the systemd unit.

SCREEN_NAME="minecraft"

if screen -list | grep -q "$SCREEN_NAME"; then
  echo "Sending restart warning and stop via screen..."
  screen -S "$SCREEN_NAME" -X stuff "$(printf '\r')"
  sleep 0.5
  screen -S "$SCREEN_NAME" -X stuff "$(printf 'say §c§lServer is stopping in 30 seconds! Please save your progress!\r')"
  sleep 30
  screen -S "$SCREEN_NAME" -X stuff "$(printf 'stop\r')"
  sleep 5
else
  echo "No screen session named $SCREEN_NAME found. If using systemd, run: sudo systemctl stop minecraft"
fi
