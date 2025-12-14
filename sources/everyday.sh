#!/usr/bin/env bash
# Este script pode ser executado manualmente (archdate) ou via automação.
set -eo pipefail 

# --- CONFIGURAÇÃO ---
# --- CONFIGURAÇÃO ---
SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do 
  DIR="$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )"
  SOURCE="$(readlink "$SOURCE")"
  [[ $SOURCE != /* ]] && SOURCE="$DIR/$SOURCE" 
done
PROJECT_ROOT="$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )"
LOG_DIR="$PROJECT_ROOT/logs"
BACKUP_DIR="$PROJECT_ROOT/backups"
BIN_DIR="$PROJECT_ROOT/bin"
CONFIG_FILE="$PROJECT_ROOT/feddate.conf"
PRO_FILE="$PROJECT_ROOT/feddate.pro"

# Default defaults
LOG_MODE="file"
REC_MODE="stdout"
SHOW_GLOSSARY_ON_ERROR="false"
CLEAN_LOGS_DAYS=7
COLOR_THEME="blue"


if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# Load Language
LANG_FILE="$PROJECT_ROOT/lang/${LANGUAGE:-en}.bash"
if [ -f "$LANG_FILE" ]; then
    source "$LANG_FILE"
else
    # Fallback if language file missing
    echo "Warning: Language file $LANG_FILE not found. Using defaults."
    source "$PROJECT_ROOT/lang/en.bash" 2>/dev/null || true
fi
# O CHECK_FILE foi removido deste script.

# Log nome mais curto: YYYY-MM-DD_routine.log
TODAY=$(date +%Y-%m-%d)
LOG_FILE="$LOG_DIR/${TODAY}_routine.log"
USERNAME="veezus"

# --- PALETA DE CORES (Final) ---
ESC_SEQ="\x1b["
RESET=$ESC_SEQ"39;49;00m"
BOLD=$ESC_SEQ"01m"

# Default blue
PRIMARY_COLOR_CODE="0;34m" # Dark Blue

case "${COLOR_THEME:-blue}" in
    cyan)   PRIMARY_COLOR_CODE="1;36m" ;;
    green)  PRIMARY_COLOR_CODE="1;32m" ;;
    purple) PRIMARY_COLOR_CODE="1;35m" ;;
    red)    PRIMARY_COLOR_CODE="1;31m" ;;
    yellow) PRIMARY_COLOR_CODE="1;33m" ;;
    magenta) PRIMARY_COLOR_CODE="1;35m" ;; # Same as purple often, but explicit naming
    white)  PRIMARY_COLOR_CODE="1;37m" ;;
    blue)   PRIMARY_COLOR_CODE="0;34m" ;; # Dark Blue (Fedora)
    *)      PRIMARY_COLOR_CODE="0;34m" ;; # Default blue
esac

C_MAIN=$ESC_SEQ"$PRIMARY_COLOR_CODE"     
C_WHITE=$ESC_SEQ"1;37m"          
C_DARK_BLUE=$ESC_SEQ"0;34m"      
C_GREY_TRANSPARENT=$ESC_SEQ"0;37m"

C_STATUS_OK=$C_MAIN       
C_STATUS_SKIP=$C_MAIN     
C_STATUS_FAILED=$ESC_SEQ"1;31m"

# --- FUNÇÕES DE SISTEMA (Mantidas) ---

get_cpu_info() {
    local cpu_raw
    cpu_raw=$(grep -m1 'model name' /proc/cpuinfo | sed 's/^.*: //')
    echo "$cpu_raw" | sed -e 's/(R)//g' -e 's/(TM)//g' -e 's/CPU//g' -e 's/@.*//g' | tr -s ' ' | xargs
}

get_memory_info() {
    local mem_total=$(free -h 2>/dev/null | awk '/^Mem:/ {print $2}')
    local mem_used=$(free -h 2>/dev/null | awk '/^Mem:/ {print $3}')
    echo "${mem_used}/${mem_total}"
}

print_system_info() {
    local kernel=$(uname -r)
    local cpu=$(get_cpu_info)
    local ram=$(get_memory_info)
    local gpu="N/A (LSPCI)" 
    
    local os_name="Linux"
    if [ -f /etc/os-release ]; then
        os_name=$(grep ^PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')
    fi

    echo -e "${C_MAIN}[*] ${C_MAIN}$MSG_HEADER_OS     ${C_WHITE}: $os_name"
    echo -e "${C_MAIN}[*] ${C_MAIN}$MSG_HEADER_KERNEL ${C_WHITE}: $kernel"
    echo -e "${C_MAIN}[*] ${C_MAIN}$MSG_HEADER_CPU    ${C_WHITE}: $cpu"
    echo -e "${C_MAIN}[*] ${C_MAIN}$MSG_HEADER_GPU    ${C_WHITE}: $gpu"
    echo -e "${C_MAIN}[*] ${C_MAIN}$MSG_HEADER_MEMORY ${C_WHITE}: $ram"
}

print_header() {
        
    echo -e "${C_MAIN}"
    cat << "EOF"
  __          _     _       _       
 / _| ___  __| | __| | __ _| |_ ___ 
| |_ / _ \/ _` |/ _` |/ _` | __/ _ \
|  _|  __/ (_| | (_| | (_| | ||  __/
|_|  \___|\__,_|\__,_|\__,_|\__\___|
                                     
EOF
    echo -e "${RESET}"

    print_system_info
    
    echo "" 
    echo -e "${C_MAIN}${BOLD}FedDate${RESET}"
    echo "" 
}

show_task() {
    local name="$1"
    local status="$2"
    local color="$3"
    
    # Calculate padding manually to handle UTF-8 correctly
    # ${#name} returns the character length, ensuring alignment for accented words
    local len=${#name}
    local target=65
    local gap=$((target - len))
    
    # Create spaces string
    local spaces=""
    if [ $gap -gt 0 ]; then
        spaces=$(printf "%*s" $gap "")
    fi

    printf "${C_MAIN}[-] ${C_GREY_TRANSPARENT}%s%s ${color}[%s]${RESET}\n" "$name" "$spaces" "$status"
}

# ---------------------------------------------------------------------
# DAILY CHECK REMOVED
# ---------------------------------------------------------------------

if [ "$LOG_MODE" == "file" ]; then
    mkdir -p "$LOG_DIR"
    mkdir -p "$BACKUP_DIR"
    echo "--- LOG STARTED: $(date) ---" > "$LOG_FILE"
fi

run_task() {
    local label="$1"; local cmd="$2"; local check_output="${3:-false}"
    
    if [ "$LOG_MODE" == "file" ]; then
        (eval "$cmd" 2>&1) | tee -a "$LOG_FILE" > /dev/null || true
    elif [ "$LOG_MODE" == "stdout" ]; then
        eval "$cmd" || true
    else # none or other
        eval "$cmd" > /dev/null 2>&1 || true
    fi
    exit_code=${PIPESTATUS[0]}

    OUTPUT=$(tail -n 50 "$LOG_FILE")
    
    if [ "$exit_code" -eq 0 ]; then
        if [ "$check_output" = "true" ] && echo "$OUTPUT" | grep -q "SKIP"; then
            show_task "$label" "SKIP" "$C_STATUS_SKIP"
        elif [ "$check_output" = "true" ] && echo "$OUTPUT" | grep -q "SUCCESS"; then
            show_task "$label" "OK" "$C_STATUS_OK"
        elif ! echo "$OUTPUT" | grep -q "ERROR"; then
            show_task "$label" "OK" "$C_STATUS_OK"
        else
            show_task "$label" "FAIL" "$C_STATUS_FAILED"
        fi
    else
        show_task "$label" "FAILED" "$C_STATUS_FAILED"
        if [ "$LOG_MODE" == "file" ]; then
             echo "$(date '+%Y-%m-%d %H:%M:%S') - ERRO: $label falhou com código $exit_code. Verifique o log." >> "$LOG_FILE"
        fi
    fi
}

# --- MAINTENANCE FUNCTIONS (Fedora Port) ---

clean_cache_non_interactive() { sudo dnf clean all; }
rebuild_font_cache() { fc-cache -fv; }
trim_journal() { sudo journalctl --vacuum-size=50M --quiet; }
rotate_feddate_logs() {
    # Only run if directory exists and retention > 0
    if [ -d "$LOG_DIR" ] && [ "${CLEAN_LOGS_DAYS:-0}" -gt 0 ]; then
        find "$LOG_DIR" -name "*_routine.log" -type f -mtime +"$CLEAN_LOGS_DAYS" -delete
    fi
}
verify_integrity() { sudo rpm -Va > /dev/null 2>&1 || true; }
ufw_status() {
    if command -v ufw >/dev/null; then
        sudo ufw status | grep -q "Status: active" && echo "SUCCESS" || echo "$MSG_SKIP_INACTIVE"
    else
        echo "$MSG_SKIP_NOT_INSTALLED"
    fi
}


# --- NEW FUNCTIONS ---
check_internet() {
    # Ping Google DNS (8.8.8.8) once with 2s timeout
    if ping -q -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

backup_pkglist() {
    dnf list installed > "$BACKUP_DIR/pkglist_${TODAY}.txt"
}

check_failed_units() {
    local failed
    failed=$(systemctl --failed --no-legend)
    if [ -n "$failed" ]; then
        echo "FAILED UNITS:"
        echo "$failed"
        return 1 # Mark as FAILED (or could be custom status) to trigger recommendation
    fi
}

check_broken_symlinks() {
    # Find broken symlinks in user home, max depth 3 to avoid slow scan, log them
    local broken
    broken=$(find "$HOME" -maxdepth 3 -xtype l -print 2>/dev/null)
    if [ -n "$broken" ]; then
        echo "BROKEN SYMLINKS:"
        echo "$broken"
        # Return 0 (Success) but log output? Or fail? 
        # Let's fail so user notices.
        return 1
    fi
}




analyze_report() {
    local log_content
    # Use the current run output from LOG_FILE if available, otherwise just generic check
    if [ "$LOG_MODE" == "file" ] && [ -f "$LOG_FILE" ]; then
        log_content=$(cat "$LOG_FILE")
    else
        return # Cannot analyze without log context in this version
    fi

    local recs=""

    # 1. Check Firewall
    if echo "$log_content" | grep -q "SKIP (Inactive)\|SKIP (UFW Not Installed)\|SALTAR"; then
         recs+="${C_MAIN}[Tip]${C_WHITE} $MSG_REC_FIREWALL: ${BOLD}sudo ufw enable${RESET}\n"
    fi

    # 2. Check DNF Locks
    if echo "$log_content" | grep -q "$MSG_TASK_DNF_UPDATE.*FAIL"; then
         recs+="${C_STATUS_FAILED}[Fix]${C_WHITE} $MSG_REC_DNF: ${BOLD}sudo rm /var/run/dnf.pid${RESET}\n"
    fi

    # 3. Check Disk Space (if cache clean failed)
    if echo "$log_content" | grep -q "$MSG_TASK_CACHE.*FAIL"; then
         recs+="${C_STATUS_FAILED}[Fix]${C_WHITE} $MSG_REC_CACHE\n"
    fi

    if echo "$log_content" | grep -q "$MSG_TASK_FAILED_UNITS.*FAIL"; then
         recs+="${C_STATUS_FAILED}[Fix]${C_WHITE} $MSG_REC_FAILED_UNITS\n"
    fi
    
    if echo "$log_content" | grep -q "$MSG_TASK_SYMLINKS.*FAIL"; then
         recs+="${C_MAIN}[Tip]${C_WHITE} $MSG_REC_SYMLINKS $LOG_FILE\n"
    fi

    # Display Recommendations
    if [ -n "$recs" ]; then
        if [ "$REC_MODE" == "stdout" ]; then
            echo ""
            echo -e "${C_MAIN}--- $MSG_REC_HEADER ---${RESET}"
            echo -e "$recs"
        elif [ "$REC_MODE" == "file" ]; then
            echo -e "--- $MSG_REC_HEADER $(date) ---\n$recs" > "$LOG_DIR/recommendations.txt"
        fi
    fi

    # Display Glossary Tip on Error
    if echo "$log_content" | grep -q "FAIL" && [ "$SHOW_GLOSSARY_ON_ERROR" == "true" ]; then
         echo ""
         echo -e "${C_STATUS_FAILED}$MSG_ERR_GLOSSARY${RESET} ${BOLD}$PROJECT_ROOT/GLOSSARY_${LANGUAGE:-en}.md${RESET}."
    fi
}

# ==============================================================================
# 2. EXECUÇÃO DAS TAREFAS
# ==============================================================================

# --- MODULAR ROUTINES ---
# Defaults are 'true' if not set, handled by: [ "${VAR:-true}" == "true" ]

do_backup() {
    [ "${TASK_PKGLIST:-true}" == "true" ] || return 0
    echo -e " ${C_WHITE}- $MSG_SEC_BACKUP ${RESET}"
    run_task "$MSG_TASK_PKGLIST" "backup_pkglist"
    echo ""
}

refresh_sudo() {
    # Refresh sudo credential cache to prevent password prompt inside gum spin
    if command -v sudo &> /dev/null; then
        sudo -v 2>/dev/null || true
    fi
}

do_update() {
    # Check if any task in section is enabled first? Or just run separators if needed.
    # To keep output clean, we print the header only if at least one task runs? 
    # For simplicity, we print section header and then tasks. Use variables to control tasks.
    
    echo -e " ${C_WHITE}- $MSG_SEC_UPDATE ${RESET}"
    
    # Refresh sudo before starting long tasks
    refresh_sudo
    
    if ! check_internet; then
        echo -e "${C_STATUS_FAILED}[!] $MSG_SEC_UPDATE: No Internet Connection. Skipping.${RESET}"
        echo ""
        return
    fi
    
    # Update Repos
    [ "${TASK_DNF_UPDATE:-true}" == "true" ] && run_task "$MSG_TASK_DNF_UPDATE" "sudo dnf check-update || true" # check-update returns 100 if updates available
    # Full Upgrade
    [ "${TASK_DNF_UPGRADE:-true}" == "true" ] && run_task "$MSG_TASK_DNF_UPGRADE" "sudo dnf upgrade -y"
    
    echo ""
}

do_clean() {
    echo -e " ${C_WHITE}- $MSG_SEC_CLEAN ${RESET}"
    [ "${TASK_CACHE:-true}" == "true" ] && run_task "$MSG_TASK_CACHE" "clean_cache_non_interactive"
    [ "${TASK_AUTOREMOVE:-true}" == "true" ] && run_task "$MSG_TASK_AUTOREMOVE" "sudo dnf autoremove -y"
    [ "${TASK_SYMLINKS:-true}" == "true" ] && run_task "$MSG_TASK_SYMLINKS" "check_broken_symlinks"
    echo ""
}

do_security() {
    echo -e " ${C_WHITE}- $MSG_SEC_SECURITY ${RESET}"
    [ "${TASK_INTEGRITY:-true}" == "true" ] && run_task "$MSG_TASK_INTEGRITY" "verify_integrity"
    [ "${TASK_FIREWALL:-true}" == "true" ] && run_task "$MSG_TASK_FIREWALL" "ufw_status" "true"
    [ "${TASK_FAILED_UNITS:-true}" == "true" ] && run_task "$MSG_TASK_FAILED_UNITS" "check_failed_units"
    echo ""
}

do_optimize() {
    echo -e " ${C_WHITE}- $MSG_SEC_OPTIMIZE ${RESET}"
    [ "${TASK_FONT:-true}" == "true" ] && run_task "$MSG_TASK_FONT" "rebuild_font_cache"
    [ "${TASK_JOURNAL:-true}" == "true" ] && run_task "$MSG_TASK_JOURNAL" "trim_journal"
    # Internal cleanup
    [ "${CLEAN_LOGS_DAYS:-0}" -gt 0 ] && run_task "Rotate FedDate Logs (> ${CLEAN_LOGS_DAYS} days)" "rotate_feddate_logs"
}

do_flatpak() {
    [ "${TASK_FLATPAK:-true}" == "true" ] || return 0
    if command -v flatpak >/dev/null; then
        echo ""
        echo -e " ${C_WHITE}- Flatpak ${RESET}"
        
        if ! check_internet; then
            echo -e "${C_STATUS_FAILED}[!] Flatpak: No Internet Connection. Skipping updates.${RESET}"
            # Still allow uninstall unused? It typically doesn't need net, but might check remote refs. 
            # Safer to skip update only? Uninstall unused is local cleanup.
            # Let's run uninstall unused even if offline, but skip update.
        else
            run_task "Flatpak Update" "sudo flatpak update -y"
        fi
        
        run_task "Flatpak Clean Unused" "sudo flatpak uninstall --unused -y"
        echo ""
    elif [ "${TASK_FLATPAK:-true}" == "true" ] && [ "${LOG_MODE}" == "stdout" ]; then
        # Only show skip meesage if explicitly enabled or standard run?
        # Actually standard run logic hides skips usually unless verbose. 
        # Just skip silently if not installed matches typical behavior.
        :
    fi
}

run_standard_routine() {
    print_header
    do_backup
    do_update
    do_clean
    do_security
    do_security
    do_optimize
    do_flatpak
    analyze_report
}

run_zen_mode() {
    print_header
    echo -e "${C_MAIN}--- $MSG_ZEN_TITLE ---${RESET}"
    echo "1) $MSG_ZEN_1" # Full
    echo "2) $MSG_ZEN_2" # Update
    echo "3) $MSG_ZEN_3" # Clean
    echo "4) $MSG_ZEN_4" # Security
    echo "5) $MSG_ZEN_5" # Backup

    echo "0) $MSG_ZEN_0"
    echo ""
    read -p "$MSG_ZEN_PROMPT" choice
    
    # Removed print_system_info calls to avoid duplication with print_header (already shown above)
    # Actually, print_header shows it. So if we choose an option, do we clear screen?
    # Simple approach: just run the routine directly below.
    
    case "$choice" in
        1) run_standard_routine ;;  # Full routine calls print_header again? YES.
           # To avoid double header in standard routine called from Zen, we might want to split standard routine logic.
           # But typically Zen clears and starts. Let's just run logic without re-printing header for sub-tasks if possible.
           # Or just accept standard routine prints header. 
           # User asked: "nao mosrtrar depois as system informations apra naos er repetido".
           # So for 2-5, we should NOT call print_system_info again.
        2) do_update; analyze_report ;;
        3) do_clean; analyze_report ;;
        4) do_security; analyze_report ;;
        5) do_backup; analyze_report ;;

        0) exit 0 ;;
        *) echo "$MSG_ZEN_INVALID"; exit 1 ;;
    esac
}

run_pro_mode() {
    PRO_FILE="$PROJECT_ROOT/feddate.pro"
    if [ ! -f "$PRO_FILE" ]; then
        echo "$MSG_PRO_TITLE"
        echo "$MSG_PRO_NOT_FOUND"
        # Create detailed template
        cat <<EOF > "$PRO_FILE"
# FedDate Pro Recipe
# Enable or Disable specific tasks.
# Default is 'true' if not present.

# --- BACKUP ---
TASK_PKGLIST=true

# --- UPDATE ---
TASK_DNF_UPDATE=true
TASK_DNF_UPGRADE=true

# --- CLEAN ---
TASK_CACHE=true
TASK_AUTOREMOVE=true
TASK_SYMLINKS=true

# --- SECURITY ---
TASK_INTEGRITY=true
TASK_FIREWALL=true
TASK_FAILED_UNITS=true

# --- OPTIMIZE ---
TASK_FONT=true
TASK_FONT=true
TASK_JOURNAL=true

# --- FLATPAK ---
TASK_FLATPAK=true

# ------------------------------------------------------------------------------
# GUIDE / GUIA
# 
# TASK_PKGLIST      : Export list (dpkg --get-selections)
# TASK_APT_UPDATE   : Refresh repositories (apt update)
# TASK_APT_UPGRADE  : System upgrade (apt full-upgrade)
# TASK_ANTIGRAVITY  : Self-update
# TASK_CACHE        : Remove cached packages (apt clean)
# TASK_AUTOREMOVE   : Remove unused dependencies (apt autoremove)
# TASK_SYMLINKS     : Check broken symlinks
# TASK_INTEGRITY    : Check consistency (dpkg -V)
# TASK_FIREWALL     : Check UFW status
# TASK_FAILED_UNITS : Check failed systemd services
# TASK_FONT         : Rebuild font cache
# TASK_JOURNAL      : Vacuum system logs
# TASK_FLATPAK      : Update and Clean Flatpak apps
# ------------------------------------------------------------------------------
EOF
        echo "$MSG_PRO_CREATED"
        exit 0
    fi
    
    # Run Pro Routine
    source "$PRO_FILE"
    
    print_header
    echo -e "${C_CYAN_STRUCT}[PRO MODE]${RESET} Recipe: $PRO_FILE"
    echo -e "${C_GREY_TRANSPARENT}Loaded configuration. Ready to start.${RESET}"
    echo ""
    
    # Confirmation Prompt
    read -p "$MSG_PRO_CONFIRM" confirm
    if [[ ! "$confirm" =~ ^[YySs]$ ]]; then
        echo "$MSG_PRO_ABORT"
        exit 0
    fi
    
    echo ""
    
    # We call the section functions. They will check the variables we sourced.
    do_backup
    do_update
    do_clean
    do_security
    do_security
    do_optimize
    do_flatpak
    
    analyze_report
}

# --- MAIN EXECUTION SWITCH ---
MODE="${1:-standard}"

case "$MODE" in
    zen)
        run_zen_mode
        ;;
    pro)
        run_pro_mode
        ;;
    uninstall)
        if [ -f "$PROJECT_ROOT/uninstall.sh" ]; then
            cp "$PROJECT_ROOT/uninstall.sh" "/tmp/feddate_uninstall.sh"
            chmod +x "/tmp/feddate_uninstall.sh"
            exec "/tmp/feddate_uninstall.sh"
        else
            echo "Error: Uninstaller not found at $PROJECT_ROOT/uninstall.sh"
            exit 1
        fi
        ;;
    *)
        run_standard_routine
        ;;
esac