#!/bin/bash

# Cores
GREEN='\033[1;32m'
CYAN='\033[1;36m'
RED='\033[1;31m'
NC='\033[0m'

SCRIPTS_DIR="./scripts"
CONFIG_FILE="./config.cfg"

# Verifica conexão com internet
check_connection() {
  if ping -c1 8.8.8.8 &>/dev/null; then
    echo -e "${GREEN}[+] Internet Connection is Available..!${NC}"
  else
    echo -e "${RED}[-] No Internet Connection..!${NC}"
  fi
}

# ASCII
banner() {
  figlet "Pentest Hub" | lolcat
  echo -e "v1.0 | Ethical Hacker GPT\n"
}

# Carrega configurações
load_config() {
  if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
  else
    echo "interface=eth0" > "$CONFIG_FILE"
    echo "rede=192.168.18.0/24" >> "$CONFIG_FILE"
    echo "wordlist=/usr/share/wordlists/rockyou.txt" >> "$CONFIG_FILE"
    echo "proxychains=false" >> "$CONFIG_FILE"
    source "$CONFIG_FILE"
  fi
}

# Menu de configurações
config_menu() {
  clear
  figlet "Config" | lolcat
  echo -e "${CYAN}1) Interface: $interface"
  echo "2) Rede: $rede"
  echo "3) Wordlist: $wordlist"
  echo "4) Proxychains: $proxychains"
  echo -n "5) Voltar${NC}\n"
  echo -ne "\n[?] Número da opção: "
  read -r op
  case "$op" in
    1) read -p "Nova interface: " interface ;;
    2) read -p "Nova rede CIDR: " rede ;;
    3) read -p "Novo caminho para wordlist: " wordlist ;;
    4) read -p "Habilitar proxychains? (true/false): " proxychains ;;
    5) return ;;
    *) echo -e "${RED}[!] Opção inválida${NC}"; sleep 1 ;;
  esac
  echo "interface=$interface" > "$CONFIG_FILE"
  echo "rede=$rede" >> "$CONFIG_FILE"
  echo "wordlist=$wordlist" >> "$CONFIG_FILE"
  echo "proxychains=$proxychains" >> "$CONFIG_FILE"
  echo -e "${GREEN}[✓] Configurações salvas.${NC}"
  sleep 1
}

# Exibe menu com colunas
list_menu_items() {
  i=1
  declare -gA TOOL_MAP
  for file in $(find "$SCRIPTS_DIR" -type f -name "*.sh" | sort); do
    name=$(basename "$file")
    cat=$(basename "$(dirname "$file")")
    desc=$(grep -m1 '^# DESC:' "$file" | cut -d':' -f2- | xargs)
    [ -z "$desc" ] && desc="(sem descrição)"
    printf "${CYAN}[%2d]${NC} %-25s → %s\n" "$i" "$cat/$name" "$desc"
    TOOL_MAP[$i]="$file"
    ((i++))
  done
  echo -e "${CYAN}[%2d]${NC} Settings                → Configurações globais" "$i"
  ((i++))
  echo -e "${CYAN}[%2d]${NC} Exit                    → Sair do Hub" "$i"
  TOOL_EXIT=$i
  TOOL_CONFIG=$((i - 1))
}

# Loop principal
main() {
  load_config
  while true; do
    clear
    check_connection
    banner
    list_menu_items

    echo -ne "\n${CYAN}[?] Tool to execute : ${NC}"
    read -r choice

    if [[ "$choice" =~ ^[0-9]+$ ]]; then
      if [[ "$choice" -eq "$TOOL_EXIT" ]]; then
        echo -e "${GREEN}[+] Saindo...${NC}"; exit 0
      elif [[ "$choice" -eq "$TOOL_CONFIG" ]]; then
        config_menu
      elif [[ -n "${TOOL_MAP[$choice]}" ]]; then
        clear
        figlet "Executing" | lolcat
        echo -e "${CYAN}${TOOL_MAP[$choice]}${NC}\n"
        bash "${TOOL_MAP[$choice]}"
      else
        echo -e "${RED}[!] Opção inválida${NC}"
      fi
    else
      echo -e "${RED}[!] Entrada inválida${NC}"
    fi

    echo -ne "\n${CYAN}[↪] Pressione ENTER para voltar ao menu...${NC}"
    read
  done
}

main
