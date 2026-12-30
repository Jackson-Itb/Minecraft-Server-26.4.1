#!/bin/bash
# Improved start script for Fabric server
# Uses Aikar's flags (still solid on Java 25). Adjust MEMORY as needed.
# Expects the Fabric launcher jar to be named server.jar (or update JAR_NAME).

set -e

MEMORY="4G"  # Change this to your desired heap (e.g. 6G, 8G)
JAR_NAME="server.jar"
SCREEN_NAME="minecraft"

# Aikar's flags (G1GC tuned for Minecraft)
JVM_FLAGS="-Xms${MEMORY} -Xmx${MEMORY} \
  -XX:+UseG1GC \
  -XX:+ParallelRefProcEnabled \
  -XX:MaxGCPauseMillis=200 \
  -XX:+UnlockExperimentalVMOptions \
  -XX:+DisableExplicitGC \
  -XX:+AlwaysPreTouch \
  -XX:G1NewSizePercent=30 \
  -XX:G1MaxNewSizePercent=40 \
  -XX:G1HeapRegionSize=8M \
  -XX:G1ReservePercent=20 \
  -XX:G1HeapWastePercent=5 \
  -XX:G1MixedGCCountTarget=4 \
  -XX:InitiatingHeapOccupancyPercent=15 \
  -XX:G1MixedGCLiveThresholdPercent=90 \
  -XX:G1RSetUpdatingPauseTimePercent=5 \
  -XX:SurvivorRatio=32 \
  -XX:+PerfDisableSharedMem \
  -XX:MaxTenuringThreshold=1 \
  -Dusing.aikars.flags=https://mcflags.emc.gs \
  -Daikars.new.flags=true"

cd "$(dirname "$0")"

if [ ! -f "$JAR_NAME" ]; then
  echo "Error: $JAR_NAME not found. Place your Fabric launcher jar here and name it server.jar (or edit JAR_NAME)."
  exit 1
fi

echo "Starting Minecraft server with ${MEMORY} RAM..."
exec java $JVM_FLAGS -jar "$JAR_NAME" nogui
