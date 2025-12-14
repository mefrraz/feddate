# ArchDate Glossary & Troubleshooting

## Status Codes
- **[OK]**: The task executed successfully. No action needed.
- **[SKIP]**: The task was skipped. This usually happens if a service is not installed, not active, or not needed.
- **[FAILED]**: The task encountered an error. Check the logs for details.

## Functions & Troubleshooting

### Update
- **System Core (Pacman)**: Updates official Arch Linux packages.
    - *If FAILED*: Check your internet connection or remove the lock file (`sudo rm /var/lib/pacman/db.lck`).
- **AUR & User Packages**: Updates user-installed packages from AUR.
    - *If FAILED*: Check if `yay` is correctly configured.
- **Antigravity Tool**: Updates the internal tools used by this system.
    - *If SKIP*: You are already on the latest version.

### Clean
- **Package Cache Cleanup**: Removes updated package versions to save space.
    - *If FAILED*: Ensure you have permission.
- **Unused Dependency Removal**: Removes "orphan" packages.
    - *If SKIP*: No orphans found (your system is clean!).

### Security
- **Filesystem Integrity Check**: Verifies if installed files match the database.
    - *If FAILED*: Some files might be corrupted. Run `pacman -Qk` manually to see which ones.
- **Firewall (UFW) Status**: Checks if the Uncomplicated Firewall is active. 
    - *If SKIP*: The firewall is installed but INACTIVE or NOT INSTALLED.
    - *Recommendation*: Install it (`sudo pacman -S ufw`) and enable it (`sudo ufw enable`).

### Optimize
- **Rebuild Font Cache**: Refreshes font lists.
    - *If FAILED*: Usually harmless, try running `fc-cache -fv` manually.
- **Systemd Journal Trim**: Clears old system logs.
    - *If FAILED*: Check if you have running services locking the journal.
- **Rebuild GRUB Configuration**: Updates the bootloader menu.
    - *If FAILED*: Dangerous! Do not reboot until you fix this. Run `sudo grub-mkconfig -o /boot/grub/grub.cfg` and check for errors.
