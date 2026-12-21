#!/usr/bin/env bash
#
# M5RND © 2026 | MIT License
#
# Run the Java app from the newest Fat Jar.
# Generic template script for quick adjustment.
#

if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
  # Sourcing guard, intended to run before setting
  # shell attributes + fall with return (not exit)
  echo "Do not source!" >&2; return 1
fi

set -euo pipefail

#===== Hardcoded Section ======================
# Fat Jar lookup dir
LIB_DIR="build/libs"

# Concrete JDK or JRE (still fine for running)
JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
#==============================================

# Resolve to absolute path,
# skipping already-absolute.
if [[ "$LIB_DIR" != /* ]]; then
  LIB_DIR="$PWD/$LIB_DIR"
fi

# Find newset Fat Jar (auto-detect)
JAR=$(
  find "$LIB_DIR" -maxdepth 1 -name '*-full.jar' \
  -printf '%T@ %p\n' 2>/dev/null \
  | sort -rn | head -n1 | cut -d' ' -f2- || true
)

# Shutdown message with hints
if [[ -z "$JAR" || ! -f "$JAR" ]]; then
  (
    echo "No fat jar found in:"
    echo "    $LIB_DIR"
    echo
    echo "Build one first, e.g:"
    echo "    $ ./gradlew shadowJar  # Shadow plugin"
    echo "    $ ./gradlew bootJar    # Spring Boot"
    echo "    $ ./gradlew <your-uber-jar-task>"
    echo
    echo "Consider ./gradlew --no-daemon ..."
  )>&2
  exit 1
fi

# Prepend PATH to resolve into the pinned Java
PATH="$JAVA_HOME/bin:$PATH"
exec java -jar "$JAR"
