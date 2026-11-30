#!/usr/bin/env bash
#---------------------------------------------------
#  ABSTRACT:  pass-packer                    v0.99
#---------------------------------------------------
#  A command-line tool that simplifies interaction
#  with "pass" program. Particularly, when creating
#  encrypted entries from the file contents.
#---------------------------------------------------
#  Copyright © 2026 M5RND · {github.com/M5RND}
#---------------------------------------------------

set -euo pipefail

function print_usage {
    echo
    echo "pass-packer - CLI tool that simplifies use of \"pass\" programm."
    echo
    echo "Usage: $0 <pass-relative-path> <content-real-path>"
    echo
    echo "Arguments:"
    echo "    <pass-relative-path> - Relative path of the pass-entry that will be"
    echo "                           created, e.g. in ~/.password-store folder."
    echo "    <content-real-path>  - Real path to the file, content of which will"
    echo "                           be stored in this new encrypted pass-entry."
    echo
    echo "Examples:"
    echo "    $0 accounts-cloud/api-keys ~/tmp/api-keys.txt"
    echo "    $0 more-secrets/outlines.md ~/personal/notes.md"
    echo
}

function main {
    #
    # Ensure that content file exists and is readable
    #
    if [ ! -f "$CONTENT_FILE" ]; then
        echo "Error: Content file ${CONTENT_FILE} not found."
        exit 1
    fi
    if [ ! -r "$CONTENT_FILE" ]; then
        echo "Error: Content file ${CONTENT_FILE} is not readable."
        exit 1
    fi

    #
    # Prevent any accidental overwrites on encrypted entries
    #
    if pass show "$PASS_ENTRY_REL_PATH" > /dev/null 2>&1; then
        echo "Aborting to prevent an accidental data loss:"
        echo
        echo "    => Encrypted entry exists on specified path."
        echo "    => Select another entry name or remove existing one manually."
        echo
        exit 1
    fi

    TIME_NOW=$(date '+%Y-%m-%d %H:%M:%S')

    #
    # Define an informative placeholder for the "password line".
    # 
    # Why does it matter: the first line of an encrypted pass-entry is
    # reserved for the password. It's better to avoid keeping there any
    # other important user content. Other space could be safely utilized
    # to store any kind of data in a plain text: .txt, .md, .json, etc.
    #
    PASSWORD_PLACEHOLDER="[ENCRYPTED PAYLOAD, NO PASSWORD. CREATED AT: ${TIME_NOW}]"

    #
    # Build pass-entry payload by combining "password-line placeholder"
    # with the content of the file containing unencrypted sensitive data.
    #
    {
        echo "$PASSWORD_PLACEHOLDER";
        cat  "$CONTENT_FILE";
    } | pass insert --multiline --force "$PASS_ENTRY_REL_PATH"

    #
    # Check if writing pass-entry succeeded
    #
    if [ $? -eq 0 ]; then
        echo "Pass entry '${PASS_ENTRY_REL_PATH}' created using content of: ${CONTENT_FILE}."
    else
        echo "Error: Failed to write pass entry '${PASS_ENTRY_REL_PATH}'."
        exit 1
    fi
}

if [ $# -lt 2 ]; then
    print_usage
    exit 1
fi
                                                                                                                                                                   
PASS_ENTRY_REL_PATH="$1" #TODO: make local
CONTENT_FILE="$2"

main "$@" #TODO: check pass command exists
