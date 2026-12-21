#!/usr/bin/env bash
#----------------------------
# M5RND © 2026 | MIT License
#----------------------------

if [[ -z "$(go list ./...)" ]]; then
    echo "No packages found in $(pwd)" >&2
    exit 1
fi

mkdir -p docs-api
mkdir -p docs-api-short

for pkg in $(go list ./...); do
    safe=$(echo "$pkg" | sed 's|^github\.com/||' | tr '/' '-')
    go doc -all "$pkg" >> "docs-api/${safe}.txt"
    go doc -short "$pkg" >> "docs-api-short/${safe}.txt"
done
