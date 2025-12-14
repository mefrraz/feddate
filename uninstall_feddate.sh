#!/usr/bin/env bash
# Script de Desinstalação do ArchDate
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

SYSTEM_BIN_PATH="/usr/local/bin/feddate"

# --- FUNÇÕES VISUAIS ---
print_header() {
    # clear 2>/dev/null || true # Cleared removed by request
    echo -e "${C_DARK_BLUE}"
    # FedDate Uninstall Combined ASCII
    cat << "EOF"
  __          _     _       _                      _     _        _ _ 
 / _| ___  __| | __| | __ _| |_ ___    _   _ _ __ (_)___| |_ __ _| | |
| |_ / _ \/ _` |/ _` |/ _` | __/ _ \  | | | | '_ \| | '_ \/ __| __/ _` | | |
|  _|  __/ (_| | (_| | (_| | ||  __/  | |_| | | | | | | | \__ \ || (_| | | |
|_|  \___|\__,_|\__,_|\__,_|\__\___|   \__,_|_| |_|_|_| |_|___/\__\__,_|_|_|
                                                                            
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
# --- INSTALL_LINK_PATH="$SCRIPT_DIR/feddate"
echo -e "${C_DARK_BLUE}--- UNINSTALLING FEDDATE ---${RESET}"
echo ""

# ===============================================
# PASSO 1: LOCALIZAR O DIRETÓRIO DE INSTALAÇÃO
# ===============================================

# 1. Verificar se o comando existe no sistema
if [ ! -L "$SYSTEM_BIN_PATH" ]; then
    show_status "Checking 'archdate' command..." "FAIL"
    echo "Warning: Command not found at $SYSTEM_BIN_PATH."
else
    # 2. Obter o caminho absoluto
    if INSTALL_LINK_PATH=$(readlink "$SYSTEM_BIN_PATH" 2>/dev/null); then
         # 3. Deduzir o diretório raiz (remover o '/everyday.sh')
         PROJECT_ROOT=$(dirname "$INSTALL_LINK_PATH")
         show_status "Found installation at ${PROJECT_ROOT}" "OK"
         
         # ===============================================
         # PASSO 2: REMOVER O COMANDO GLOBAL
         # ===============================================
         if [ -f "$PROJECT_ROOT/setup.sh" ]; then
             if sudo "$PROJECT_ROOT/setup.sh" uninstall > /dev/null 2>&1; then
                  show_status "Removing global command..." "OK"
             else
                  sudo rm -f "$SYSTEM_BIN_PATH"
                  show_status "Removing global command (manual)..." "OK"
             fi
         else
             sudo rm -f "$SYSTEM_BIN_PATH"
             show_status "Removing global command (manual)..." "OK"
         fi
         
         # ===============================================
         # PASSO 3: REMOVER A PASTA DE INSTALAÇÃO
         # ===============================================
         if [ -d "$PROJECT_ROOT" ]; then
             if sudo rm -rf "$PROJECT_ROOT"; then
                 show_status "Removing installation directory..." "OK"
             else
                 show_status "Removing installation directory..." "FAIL"
                 echo "Error removing $PROJECT_ROOT. Try running with sudo."
             fi
         fi
         
    else
         show_status "Resolving installation path..." "FAIL"
    fi
fi



echo ""
echo -e "${C_DARK_BLUE}${BOLD}UNINSTALLATION COMPLETE / DESINSTALAÇÃO CONCLUÍDA!${RESET}"
echo ""
