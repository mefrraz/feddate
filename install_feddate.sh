#!/usr/bin/env bash
set -eo pipefail

# --- CONFIGURAÇÃO VISUAL ---
ESC_SEQ="\x1b["
RESET=$ESC_SEQ"39;49;00m"
BOLD=$ESC_SEQ"01m"
C_BLUE=$ESC_SEQ"1;34m"
C_DARK_BLUE=$ESC_SEQ"0;34m"
C_GREY=$ESC_SEQ"0;37m"
C_GREEN=$ESC_SEQ"1;32m"
C_RED=$ESC_SEQ"1;31m"

# INSTALL_DIR is the directory containing this script
INSTALL_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
BIN_LINK="/usr/local/bin/feddate"
SOURCES_DIR="$INSTALL_DIR/sources"
DEST_DIR="$INSTALL_DIR/feddate" # Install into a clean 'feddate' subdirectory

# --- FUNÇÕES VISUAIS ---
print_header() {
    # clear 2>/dev/null || true (Disabled by user request)
    echo -e "${C_DARK_BLUE}"
    # Horizontal Combined ASCII Art (FedDate)
    cat << "EOF"
  __          _     _       _           _           _        _ _ 
 / _| ___  __| | __| | __ _| |_ ___    (_)_ __  ___| |_ __ _| | |
| |_ / _ \/ _` |/ _` |/ _` | __/ _ \   | | '_ \/ __| __/ _` | | |
|  _|  __/ (_| | (_| | (_| | ||  __/   | | | | \__ \ || (_| | | |
|_|  \___|\__,_|\__,_|\__,_|\__\___|   |_|_| |_|___/\__\__,_|_|_|
                                                                     
EOF
    echo -e "${RESET}"
}

show_status() {
    local message="$1"
    local status="$2" # OK or FAIL
    local padding=60
    local len=${#message}
    local gap=$((padding - len))
    local spaces=""
    if [ $gap -gt 0 ]; then spaces=$(printf "%*s" $gap ""); fi
    
    if [ "$status" == "OK" ]; then
        echo -e "${C_DARK_BLUE}[+] ${C_GREY}${message}${spaces}${C_DARK_BLUE}[OK]${RESET}"
    else
        echo -e "${C_DARK_BLUE}[!] ${C_GREY}${message}${spaces}${C_RED}[FAILED]${RESET}"
    fi
}

# --- INICIO ---
print_header

# 1. SELEÇÃO DE IDIOMA (Default to English)
SELECTED_LANG="en"

echo ""
echo -e "${C_DARK_BLUE}--- STARTING INSTALLATION ---${RESET}"

# 2. PREPARAR DIRETÓRIOS
# Refresh sudo credentials to prevent setup.sh from failing due to hidden prompt
if sudo -v; then
    # Keep sudo alive
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
else
    echo -e "${C_RED}Error: Sudo access required for installation.${RESET}"
    exit 1
fi

show_status "Creating directory structure..." "OK"
# Create the base directory
mkdir -p "$DEST_DIR"
mkdir -p "$DEST_DIR/logs"
mkdir -p "$DEST_DIR/backups"
mkdir -p "$DEST_DIR/bin"
mkdir -p "$DEST_DIR/lang"

# 3. COPIAR FICHEIROS
# Resolve absolute path of current script directory
# SCRINSTALL_DIR="/opt/debdate"

if [ ! -d "$SOURCES_DIR" ]; then
    show_status "Start installation..." "FAIL"
    echo "Error: 'sources' directory not found at $SOURCES_DIR"
    exit 1
fi

# Copy main scripts from sources/
# Copy files from sources to root (overwrite if needed)
cp "$SOURCES_DIR/everyday.sh" "$DEST_DIR/"
cp -n "$SOURCES_DIR/feddate.conf" "$DEST_DIR/" || true # Do not overwrite config if exists
cp "$SOURCES_DIR/setup.sh" "$DEST_DIR/"
cp "$INSTALL_DIR/uninstall_feddate.sh" "$DEST_DIR/uninstall.sh"
chmod +x "$DEST_DIR/everyday.sh"
chmod +x "$DEST_DIR/setup.sh"
chmod +x "$DEST_DIR/uninstall.sh"
show_status "Copying core scripts..." "OK"

# Copy language files
cp -r "$SOURCES_DIR/lang/"* "$DEST_DIR/lang/"
show_status "Copying language packs..." "OK"

# Copy glossary
if ls "$SOURCES_DIR"/GLOSSARY_*.md 1> /dev/null 2>&1; then
    cp "$SOURCES_DIR"/GLOSSARY_*.md "$DEST_DIR/"
    show_status "Copying documentation..." "OK"
fi

# 4. CONFIGURAR IDIOMA
# Use sed to replace the language in the installed conf
sed -i "s/^LANGUAGE=.*/LANGUAGE=\"$SELECTED_LANG\"/" "$DEST_DIR/feddate.conf"
show_status "Configuring language ($SELECTED_LANG)..." "OK"

# 5. INSTALAR COMANDO GLOBAL
echo ""
echo -e "${C_DARK_BLUE}--- REGISTERING COMMAND ---${RESET}"
# Run setup.sh inside the destination to register the command
if output=$("$DEST_DIR/setup.sh" install 2>&1); then
    show_status "Linking 'feddate' to /usr/local/bin..." "OK"
else
    show_status "Linking 'feddate' to /usr/local/bin..." "FAIL"
    echo -e "${C_RED}Error running setup.sh:${RESET}"
    echo "$output"
    exit 1
fi

echo ""
echo -e "${C_DARK_BLUE}${BOLD}INSTALLATION COMPLETE / INSTALAÇÃO CONCLUÍDA!${RESET}"
echo ""
echo -e "Run ${C_DARK_BLUE}${BOLD}feddate${RESET} to start."
echo -e "Execute ${C_DARK_BLUE}${BOLD}feddate zen${RESET} for interactive mode."
echo ""