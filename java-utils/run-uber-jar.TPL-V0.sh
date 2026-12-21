#!/usr/bin/env bash
#
# M5RND © 2026 | MIT License
#
# Run the Java app from the newest Fat Jar.
# Generic template script for quick adjustment.
#
set -euo pipefail

#===== Hardcoded Section ======================
# Fat Jar lookup dir
LIB_DIR="build/libs"

# Concrete JDK or JRE (fine for running)
JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
#==============================================

# Find newset Fat Jar
JAR=$(
  find "$LIB_DIR" -maxdepth 1 -name '*-full.jar' \
  -printf '%T@ %p\n' 2>/dev/null \
  | sort -rn | head -n1 | cut -d' ' -f2- || true
)

# Shutdown message with hints
if [[ -z "$JAR" || ! -f "$JAR" ]]; then
  (
    echo "No fat jar found in: $LIB_DIR"
    echo "Build one first, e.g:"
    echo
    echo "$ ./gradlew shadowJar  # Shadow plugin"
    echo "$ ./gradlew bootJar    # Spring Boot"
    echo "$ ./gradlew <your-uber-jar-task>"
    echo
    echo "Consider ./gradlew --no-daemon ..."
  )>&2
  exit 1
fi

# Prepend PATH to resolve into the pinned Java
PATH="$JAVA_HOME/bin:$PATH"
exec java -jar "$JAR"
