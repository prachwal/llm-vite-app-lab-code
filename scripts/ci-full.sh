#!/bin/bash

# =============================================================================
# Zaawansowany skrypt budowy z kontrolą błędów i logowaniem
# =============================================================================

set -euo pipefail  # Zakończ przy błędzie, niezdefiniowanej zmiennej lub błędzie pipe

# Konfiguracja
readonly SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_DIR="${SCRIPT_DIR}/logs"
readonly BACKUP_DIR="${SCRIPT_DIR}/backups"
readonly LOG_FILE="${LOG_DIR}/build-$(date +%Y%m%d-%H%M%S).log"
readonly LOCK_FILE="/tmp/${SCRIPT_NAME}.lock"
readonly MAX_RETRIES=3
readonly RETRY_DELAY=5
readonly BACKUP_RETENTION_DAYS=3

# Kolory dla terminala
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Funkcje pomocnicze
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Utwórz katalog na logi jeśli nie istnieje
    mkdir -p "${LOG_DIR}"
    
    echo -e "${timestamp} [${level}] ${message}" | tee -a "${LOG_FILE}"
}

log_info() {
    log "INFO" "$*"
    echo -e "${BLUE}ℹ ${*}${NC}"
}

log_success() {
    log "SUCCESS" "$*"
    echo -e "${GREEN}✓ ${*}${NC}"
}

log_warning() {
    log "WARNING" "$*"
    echo -e "${YELLOW}⚠ ${*}${NC}"
}

log_error() {
    log "ERROR" "$*"
    echo -e "${RED}✗ ${*}${NC}" >&2
}

# Funkcja oczyszczania przy wyjściu
cleanup() {
    local exit_code=$?
    
    if [[ $exit_code -eq 0 ]]; then
        log_success "Skrypt zakończony pomyślnie"
        print_summary
    else
        log_error "Skrypt zakończony z błędem (kod: $exit_code)"
    fi
    
    # Usuń plik blokady
    [[ -f "$LOCK_FILE" ]] && rm -f "$LOCK_FILE"
    
    # Archiwizuj stare logi (zachowaj tylko 10 najnowszych)
    find "$LOG_DIR" -name "build-*.log" -type f | sort | head -n -10 | xargs -r rm -f
    
    exit $exit_code
}

# Obsługa sygnałów
trap cleanup EXIT
trap 'log_error "Otrzymano sygnał przerwania"; exit 130' INT TERM

# Sprawdź czy skrypt już działa
check_lock() {
    if [[ -f "$LOCK_FILE" ]]; then
        local pid=$(cat "$LOCK_FILE" 2>/dev/null || echo "")
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            log_error "Skrypt już działa (PID: $pid)"
            exit 1
        else
            log_warning "Znaleziono stary plik blokady, usuwam..."
            rm -f "$LOCK_FILE"
        fi
    fi
    
    echo $$ > "$LOCK_FILE"
}

# Sprawdź wymagania systemowe
check_requirements() {
    log_info "Sprawdzanie wymagań systemowych..."
    
    local required_commands=("npm" "node")
    local missing_commands=()
    
    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_commands+=("$cmd")
        fi
    done
    
    if [[ ${#missing_commands[@]} -gt 0 ]]; then
        log_error "Brakujące komendy: ${missing_commands[*]}"
        log_error "Zainstaluj Node.js i npm przed uruchomieniem skryptu"
        exit 1
    fi
    
    # Sprawdź czy package.json istnieje
    if [[ ! -f "package.json" ]]; then
        log_error "Brak pliku package.json w bieżącym katalogu"
        exit 1
    fi
    
    log_success "Wszystkie wymagania spełnione"
}

# Sprawdź dostępność skryptów npm
check_npm_scripts() {
    log_info "Sprawdzanie dostępności skryptów npm..."
    
    local required_scripts=("test:run" "build" "storybook:build")
    local optional_scripts=("docs:build")
    local missing_scripts=()
    local missing_optional=()
    
    # Sprawdź wymagane skrypty
    for script in "${required_scripts[@]}"; do
        if ! npm run-script --list 2>/dev/null | grep -q "^  $script$"; then
            missing_scripts+=("$script")
        fi
    done
    
    # Sprawdź opcjonalne skrypty
    for script in "${optional_scripts[@]}"; do
        if ! npm run-script --list 2>/dev/null | grep -q "^  $script$"; then
            missing_optional+=("$script")
        fi
    done
    
    if [[ ${#missing_scripts[@]} -gt 0 ]]; then
        log_error "Brakujące wymagane skrypty npm: ${missing_scripts[*]}"
        exit 1
    fi
    
    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        log_warning "Brakujące opcjonalne skrypty npm: ${missing_optional[*]} (będą pominięte)"
    fi
    
    log_success "Wszystkie wymagane skrypty npm dostępne"
}

# Wykonaj komendę z retry
execute_with_retry() {
    local cmd="$1"
    local description="$2"
    local attempt=1
    
    while [[ $attempt -le $MAX_RETRIES ]]; do
        log_info "Wykonywanie: $description (próba $attempt/$MAX_RETRIES)"
        
        if eval "$cmd"; then
            log_success "$description - ukończone pomyślnie"
            return 0
        else
            local exit_code=$?
            if [[ $attempt -eq $MAX_RETRIES ]]; then
                log_error "$description - niepowodzenie po $MAX_RETRIES próbach (kod: $exit_code)"
                return $exit_code
            else
                log_warning "$description - niepowodzenie, ponawiam za ${RETRY_DELAY}s..."
                sleep $RETRY_DELAY
                ((attempt++))
            fi
        fi
    done
}

# Sprawdź dostępne miejsce na dysku
check_disk_space() {
    local min_space_mb=1000  # 1GB minimum
    local available_space=$(df . | tail -1 | awk '{print int($4/1024)}')
    
    if [[ $available_space -lt $min_space_mb ]]; then
        log_error "Niewystarczające miejsce na dysku: ${available_space}MB (wymagane: ${min_space_mb}MB)"
        exit 1
    fi
    
    log_info "Dostępne miejsce na dysku: ${available_space}MB"
}

# Wykonaj backup jeśli istnieją katalogi docelowe
backup_existing_dirs() {
    local dirs_to_backup=("public/storybook" "public/docs")
    local backup_created=false
    local backup_timestamp=$(date +%Y%m%d-%H%M%S)
    local current_backup_dir="${BACKUP_DIR}/${backup_timestamp}"
    
    # Sprawdź czy są katalogi do backup
    for dir in "${dirs_to_backup[@]}"; do
        if [[ -d "$dir" ]]; then
            backup_created=true
            break
        fi
    done
    
    if [[ "$backup_created" == false ]]; then
        log_info "Brak katalogów do backupu"
        return 0
    fi
    
    # Usuń stare backupy
    cleanup_old_backups
    
    # Utwórz katalog backup
    mkdir -p "$current_backup_dir"
    log_info "Tworzenie kopii zapasowej w katalogu: $current_backup_dir"
    
    for dir in "${dirs_to_backup[@]}"; do
        if [[ -d "$dir" ]]; then
            cp -r "$dir" "$current_backup_dir/"
            local size=$(du -sh "$current_backup_dir/$(basename "$dir")" 2>/dev/null | cut -f1 || echo "nieznany")
            log_info "Kopia zapasowa: $dir -> $current_backup_dir/ (rozmiar: $size)"
        fi
    done
    
    log_success "Kopia zapasowa utworzona pomyślnie"
}

# Usuń stare kopie zapasowe
cleanup_old_backups() {
    if [[ ! -d "$BACKUP_DIR" ]]; then
        return 0
    fi
    
    log_info "Usuwanie kopii zapasowych starszych niż $BACKUP_RETENTION_DAYS dni..."
    
    local deleted_count=0
    local total_size_before=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1 || echo "0")
    
    # Znajdź i usuń stare katalogi backup
    while IFS= read -r -d '' backup_dir; do
        if [[ -d "$backup_dir" ]]; then
            local backup_size=$(du -sh "$backup_dir" 2>/dev/null | cut -f1 || echo "nieznany")
            rm -rf "$backup_dir"
            log_info "Usunięto stary backup: $(basename "$backup_dir") (rozmiar: $backup_size)"
            ((deleted_count++))
        fi
    done < <(find "$BACKUP_DIR" -maxdepth 1 -type d -mtime +$BACKUP_RETENTION_DAYS -print0 2>/dev/null)
    
    if [[ $deleted_count -gt 0 ]]; then
        local total_size_after=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1 || echo "0")
        log_success "Usunięto $deleted_count starych kopii zapasowych (rozmiar przed: $total_size_before, po: $total_size_after)"
    else
        log_info "Brak starych kopii zapasowych do usunięcia"
    fi
}

# Monitoruj użycie zasobów
monitor_resources() {
    local pid=$1
    local cmd_name=$2
    
    while kill -0 $pid 2>/dev/null; do
        local cpu_usage=$(ps -p $pid -o %cpu= 2>/dev/null | tr -d ' ' || echo "0")
        local mem_usage=$(ps -p $pid -o %mem= 2>/dev/null | tr -d ' ' || echo "0")
        
        if [[ -n "$cpu_usage" && -n "$mem_usage" ]]; then
            log "RESOURCE" "$cmd_name - CPU: ${cpu_usage}%, MEM: ${mem_usage}%"
        fi
        
        sleep 10
    done &
}

# Wyświetl podsumowanie
print_summary() {
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    
    echo
    log_info "==================== PODSUMOWANIE ===================="
    log_info "Czas wykonania: ${minutes}m ${seconds}s"
    log_info "Plik logu: $LOG_FILE"
    
    if [[ -d "public/storybook" ]]; then
        local storybook_size=$(du -sh public/storybook 2>/dev/null | cut -f1 || echo "nieznany")
        log_info "Rozmiar Storybook: $storybook_size"
    fi
    
    if [[ -d "public/docs" ]]; then
        local docs_size=$(du -sh public/docs 2>/dev/null | cut -f1 || echo "nieznany")
        log_info "Rozmiar dokumentacji: $docs_size"
    fi
    
    log_info "======================================================="
}

# Główna funkcja
main() {
    local start_time=$(date +%s)
    
    echo
    log_info "Uruchamianie skryptu budowy: $SCRIPT_NAME"
    log_info "Katalog roboczy: $PWD"
    log_info "Node.js: $(node --version 2>/dev/null || echo 'nieznana')"
    log_info "npm: $(npm --version 2>/dev/null || echo 'nieznana')"
    echo
    
    # Sprawdzenia wstępne
    check_lock
    check_requirements
    check_npm_scripts
    check_disk_space
    
    # Wykonaj backup (jeśli nie pominięte)
    if [[ "$NO_BACKUP" == false ]]; then
        backup_existing_dirs
    else
        log_warning "Pomijam tworzenie kopii zapasowej (--no-backup)"
    fi
    
    # Wykonaj testy (jeśli nie pominięte)
    if [[ "$SKIP_TESTS" == false ]]; then
        execute_with_retry "npm run test:run" "Uruchamianie testów"
    else
        log_warning "Pomijam testy (--skip-tests)"
    fi
    
    # Wykonaj build
    execute_with_retry "npm run build" "Budowanie aplikacji"
    
    # Usuń stare katalogi dokumentacji
    log_info "Usuwanie starych katalogów dokumentacji..."
    rm -rf public/storybook
    if [[ -d "public/docs" ]]; then
        rm -rf public/docs
        log_info "Usunięto public/docs"
    fi
    log_success "Stare katalogi usunięte"
    
    # Zbuduj Storybook
    execute_with_retry "npm run storybook:build" "Budowanie Storybook"
    
    # Zbuduj dokumentację (jeśli dostępne)
    if npm run-script --list 2>/dev/null | grep -q "^  docs:build$"; then
        execute_with_retry "npm run docs:build" "Budowanie dokumentacji"
    else
        log_warning "Skrypt 'docs:build' nie jest dostępny - pomijam budowanie dokumentacji"
    fi
    
    log_success "Wszystkie etapy ukończone pomyślnie!"
}

# Parsowanie argumentów
show_help() {
    cat << EOF
Użycie: $SCRIPT_NAME [OPCJE]

Zaawansowany skrypt budowy z kontrolą błędów i logowaniem.

OPCJE:
    -h, --help      Wyświetl tę pomoc
    -v, --verbose   Tryb szczegółowy
    --skip-tests    Pomiń uruchamianie testów
    --no-backup     Nie twórz kopii zapasowej

PRZYKŁADY:
    $SCRIPT_NAME
    $SCRIPT_NAME --verbose
    $SCRIPT_NAME --skip-tests --no-backup

EOF
}

# Parsuj argumenty
SKIP_TESTS=false
NO_BACKUP=false
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        --skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        --no-backup)
            NO_BACKUP=true
            shift
            ;;
        *)
            log_error "Nieznany argument: $1"
            show_help
            exit 1
            ;;
    esac
done

# Ustaw verbose jeśli wymagane
if [[ "$VERBOSE" == true ]]; then
    set -x
fi

# Uruchom główną funkcję
start_time=$(date +%s)
main "$@"