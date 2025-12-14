# English Language Definitions

# Headers
MSG_HEADER_OS="OS"
MSG_HEADER_KERNEL="Kernel"
MSG_HEADER_CPU="CPU"
MSG_HEADER_GPU="GPU"
MSG_HEADER_MEMORY="Memory"

# Sections
MSG_SEC_UPDATE="Update"
MSG_SEC_CLEAN="Clean"
MSG_SEC_SECURITY="Security"
MSG_SEC_OPTIMIZE="Optimize"

# Tasks
MSG_TASK_PACMAN="System Core (Pacman)"
MSG_TASK_AUR="AUR & User Packages"
MSG_TASK_DNF_UPDATE="Check Updates (DNF)"
MSG_TASK_DNF_UPGRADE="System Upgrade (DNF)"
MSG_TASK_AUTOREMOVE="Remove Unused Dependencies"
MSG_TASK_ANTIGRAVITY="Antigravity Tool"
MSG_TASK_CACHE="Package Cache Cleanup"
MSG_TASK_ORPHANS="Unused Dependency Removal"
MSG_TASK_INTEGRITY="Filesystem Integrity Check"
MSG_TASK_FIREWALL="Firewall (UFW) Status"
MSG_TASK_FONT="Rebuild Font Cache"
MSG_TASK_JOURNAL="Systemd Journal Trim (50M)"
MSG_TASK_GRUB="Rebuild GRUB Configuration"

# Messages
MSG_SKIP_INACTIVE="SKIP (Inactive)"
MSG_SKIP_NOT_INSTALLED="SKIP (UFW Not Installed)"
MSG_REC_HEADER="Recommendations"
MSG_REC_FIREWALL="[Tip] Firewall is inactive. Enable for security"
MSG_REC_PACMAN="[Fix] Pacman failed. Check internet or lock"
MSG_REC_DNF="[Fix] DNF failed. Check internet or /var/run/dnf.pid"
MSG_REC_CACHE="[Fix] Cache clean failed. You might be out of space or using a different package manager."
MSG_ERR_GLOSSARY="Some tasks failed. See"

# Setup Script
MSG_SETUP_INSTALLING="Installing 'archdate' command..."
MSG_SETUP_LINKING="Linking"
MSG_SETUP_SUCCESS="Success! You can now run 'archdate' from anywhere."
MSG_SETUP_ERR_LINK="Error: Failed to create symlink."
MSG_SETUP_REMOVING="removing 'archdate' command..."
MSG_SETUP_REMOVED="'archdate' command removed."
MSG_SETUP_REMOVED="'archdate' command removed."
MSG_SETUP_NOT_INSTALLED="Command currently not installed or not a link."
# Setup FedDate overrides
MSG_SETUP_INSTALLING="Installing 'feddate' command..."
MSG_SETUP_SUCCESS="Success! You can now run 'feddate' from anywhere."
MSG_SETUP_REMOVING="removing 'feddate' command..."
MSG_SETUP_REMOVED="'feddate' command removed."

# New Sections/Tasks
MSG_SEC_BACKUP="Backup"
MSG_TASK_PKGLIST="Backup Package List"
MSG_TASK_FAILED_UNITS="Check Failed Systemd Units"
MSG_TASK_SYMLINKS="Check Broken Symlinks (Home)"

# Recommendations
MSG_REC_FAILED_UNITS="[Fix] Systemd units failed. Check: systemctl --failed"
MSG_REC_SYMLINKS="[Tip] Broken symlinks found. Logged to: "

# Zen Mode
MSG_ZEN_TITLE="Zen Mode - Select Routine"
MSG_ZEN_1="Full Routine"
MSG_ZEN_2="Update Only"
MSG_ZEN_3="Clean Only"
MSG_ZEN_4="Security Check"
MSG_ZEN_5="Backup Only"
MSG_ZEN_0="Exit"
MSG_ZEN_PROMPT="Option: "
MSG_ZEN_INVALID="Invalid option."

# Pro Mode
MSG_PRO_TITLE="Pro Mode - Config based execution"
MSG_PRO_NOT_FOUND="Recipe file 'archdate.pro' not found. Creating template..."
MSG_PRO_CREATED="Template created. Edit 'archdate.pro' and run again."
MSG_PRO_CONFIRM="Execute this recipe? [y/N] "
MSG_PRO_ABORT="Aborted."
