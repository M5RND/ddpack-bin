#!/bin/bash
#----------------------------
# M5RND © 2026 | MIT License
#----------------------------

# ------------------------------------------------------------------------------
# ABSTRACT
#
# Automates the download, renaming, and extraction of a Chrome extension.
# Uses the current directory to create a folder with an unpacked extension.
#
# DETAILS
#
# - Validates that you passed an ID.
# - Downloads the .crx file directly.
# - Renames it to .zip
# - Extracts the contents into a folder named after the ID.
# - Cleans up the temporary .zip file.
# - Prints the exact path you need to select in "Load unpacked" menu.
#
# NOTE
#
# If the download fails, try changing the prodversion number in the script.
# ------------------------------------------------------------------------------

set -e

# --- NOT QUITE CONFIG, BUT A PLACE FOR TWEAKS ---------------------------------

function construct_download_url {
    local extension_id="$1"
    local prodversion="130.0"
    local acceptformat="crx3"

    # Extension Download Endpoint Params
    #
    # prodversion:    Set to a recent version to avoid "outdated client" blocks
    # x=id:           The extension ID
    # installsource:  "ondemand" (like adding from store) + "uc" (user click)
    # acceptformat:   "crx3" (modern format)

    echo "\
https://clients2.google.com/service/update2/crx\
?response=redirect&prodversion=${prodversion}\
&x=id%3D${extension_id}%26installsource%3Dondemand%26uc\
&acceptformat=${acceptformat}"
}

# --- ARGUMENTS CHECK ----------------------------------------------------------

# Extension ID must be provided
if [ -z "$1" ]; then
    echo "Usage: $0 <extension_id>"
    exit 1
fi

# --- MAIN LOGIC ---------------------------------------------------------------

EXT_ID="$1"
OUTPUT_DIR="."
OUTPUT_FOLDER="$OUTPUT_DIR/${EXT_ID}"
OUTPUT_ZIP="$OUTPUT_DIR/${EXT_ID}.zip"
CRX_FILE="$OUTPUT_DIR/${EXT_ID}.crx"

# Create download dir if it doesn't exist
mkdir -p "$OUTPUT_DIR"

echo "📥 Downloading extension: $EXT_ID"

# Construct the full URL for the extension ID
DOWNLOAD_URL=$(construct_download_url "$EXT_ID")

echo
echo "CRX Download URL: $DOWNLOAD_URL"
echo

# Download the CRX file
# Using -L to follow redirects and -o to save as .crx
curl -L "$DOWNLOAD_URL" -o "$CRX_FILE"

echo

if [ ! -f "$CRX_FILE" ] || [ ! -s "$CRX_FILE" ]; then
    echo "❌ Error: Failed to download the CRX file."
    rm -f "$CRX_FILE"
    exit 1
fi

echo "✔  Download complete."

# Check if the target folder already exists
if [ -d "$OUTPUT_FOLDER" ]; then
    echo "⚠️  Warning: Folder '$OUTPUT_FOLDER' already exists."
    echo "   Contents in this folder will be overwritten if you proceed."
    read -p "❯  Do you want to remove the existing folder? (Y/N): " -r

    if [[ ! $REPLY =~ ^[Yy] ]]; then
        echo "❌ Aborted. No changes made."
        exit 0
    fi

    # Optional: Move to backup instead of deleting immediately
    # Uncomment the line below if you prefer to keep a backup
    # mv "$OUTPUT_FOLDER" "${OUTPUT_FOLDER}.backup.$(date +%s)"

    # If you are sure, remove it
    rm -rf "$OUTPUT_FOLDER"
    echo "🗑️ Existing folder removed."
fi

echo "❯  Converting CRX to ZIP..."

# Rename to .zip (CRX is a ZIP with a header)
mv "$CRX_FILE" "$OUTPUT_ZIP"

echo "❯  Extracting..."

# Unzip and suppress non-zero exit code (CRX "1321 extra bytes")
unzip -o -q "$OUTPUT_ZIP" -d "$OUTPUT_FOLDER" 2>/dev/null || true

# Exit code has no meaning, just check extracted content
echo "❯  Vefifying extracted files..."

if [ ! -f "$OUTPUT_FOLDER/manifest.json" ]; then
    echo "❌ Error: Failed to find 'manifest.json' among unpacked files."
    echo "   The downloaded file might be corrupted or not a valid extension."
    exit 1
fi

# Resolve the path to absolute before printing
ABS_OUTPUT_FOLDER=$(realpath "$OUTPUT_FOLDER")

echo "✔  Success! Extension extracted to: $OUTPUT_FOLDER"
echo
echo "👉 Open 'Extensions' page, enable 'Developer mode', and click 'Load unpacked'."
echo "👉 Select the folder: $ABS_OUTPUT_FOLDER"

# Cleanup zip
rm "$OUTPUT_ZIP"
