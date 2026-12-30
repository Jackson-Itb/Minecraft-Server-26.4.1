#!/bin/bash
SCREEN_NAME="minecraft"

# Flush any leftover input
screen -S "$SCREEN_NAME" -X stuff "$(printf '\r')"
sleep 0.5

# Send the warning message
screen -S "$SCREEN_NAME" -X stuff "$(printf 'say §c§lServer is restarting in 30 seconds! Please save your progress!\r')"

sleep 30

# Actually stop the server
screen -S "$SCREEN_NAME" -X stuff "$(printf 'stop\r')"

# Give it a moment to shut down
sleep 5
