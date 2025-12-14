#!/usr/bin/env bash
# Setup script for FedDate
# Can be run to install (register) or uninstall the system command.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_SCRIPT="$SCRIPT_DIR/everyday.sh"
SYSTEM_BIN_PATH="/usr/local/bin/feddate"

usage() {
    echo "Usage: $0 [install|uninstall]"
    exit 1
}

# Load Config & Language
CONFIG_FILE="$SCRIPT_DIR/feddate.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi
LANG_FILE="$SCRIPT_DIR/lang/${LANGUAGE:-en}.bash"
if [ -f "$LANG_FILE" ]; then
    source "$LANG_FILE"
else
    # Fallback default hardcoded if missing
    MSG_SETUP_INSTALLING="Installing 'feddate' command..."
    MSG_SETUP_LINKING="Linking"
    MSG_SETUP_SUCCESS="Success! You can now run 'feddate' from anywhere."
    MSG_SETUP_ERR_LINK="Error: Failed to create symlink."
    MSG_SETUP_REMOVING="removing 'feddate' command..."
    MSG_SETUP_REMOVED="'feddate' command removed."
    MSG_SETUP_NOT_INSTALLED="Command currently not installed or not a link."
fi

if [ "$#" -ne 1 ]; then
    usage
fi

ACTION="$1"

if [ "$ACTION" == "install" ]; then
    echo "$MSG_SETUP_INSTALLING"
    if [ ! -f "$TARGET_SCRIPT" ]; then
        echo "Error: $TARGET_SCRIPT not found."
        exit 1
    fi

    # Make sure target is executable
    chmod +x "$TARGET_SCRIPT"

    # Create/Update Symlink
    echo "$MSG_SETUP_LINKING $SYSTEM_BIN_PATH -> $TARGET_SCRIPT"
    sudo rm -f "$SYSTEM_BIN_PATH"
    if sudo ln -s "$TARGET_SCRIPT" "$SYSTEM_BIN_PATH"; then
        echo "$MSG_SETUP_SUCCESS"
    else
        echo "$MSG_SETUP_ERR_LINK"
        exit 1
    fi
    
elif [ "$ACTION" == "uninstall" ]; then
    echo "$MSG_SETUP_REMOVING"
    if [ -L "$SYSTEM_BIN_PATH" ]; then
        sudo rm "$SYSTEM_BIN_PATH"
        echo "$MSG_SETUP_REMOVED"
    else
        echo "$MSG_SETUP_NOT_INSTALLED"
    fi

else
    usage
fi
