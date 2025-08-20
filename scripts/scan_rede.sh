#!/bin/bash

# DESC: Busca informações de ativos na rede atual
# Autor: flame
# Uso: ./scan_rede.sh

# Verifica se está como root
if [ "$EUID" -ne 0 ]; then
  echo "[!] Rode como root: sudo $0"
  exit 1
fi

# Dependências
command -v nmap >/dev/null 2>&1 || { echo >&2 "[!] Nmap não está instalado."; exit 1; }
command -v arp-scan >/dev/null 2>&1 || { echo >&2 "[!] arp-scan não está instalado. Rode: sudo apt install arp-scan"; exit 1; }

# Detecta IP + CIDR automaticamente
IP_CIDR=$(ip -4 addr show eth0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}/\d+')
INTERFACE="eth0"

# Fallback: tenta outras interfaces
if [ -z "$IP_CIDR" ]; then
  IP_CIDR=$(ip -4 addr show | grep -v "127.0.0.1" | grep -oP '(?<=inet\s)\d+(\.\d+){3}/\d+' | head -n1)
  INTERFACE=$(ip route | grep kernel | awk '{print $3; exit}')
fi

if [ -z "$IP_CIDR" ]; then
  echo "[!] Não foi possível detectar a rede. Verifique sua conexão."
  exit 1
fi

echo "[+] Rede detectada: $IP_CIDR"
echo "[+] Interface usada: $INTERFACE"

# Cria pasta de logs
mkdir -p ~/scan_logs
DATA=$(date +%F_%H-%M-%S)

echo "[*] Iniciando varredura Nmap com detecção de SO e serviços..."
nmap -O -sV $IP_CIDR -oN ~/scan_logs/nmap_scan_$DATA.txt

echo "[*] Executando arp-scan para identificar fabricantes (MAC)..."
arp-scan --interface=$INTERFACE $IP_CIDR > ~/scan_logs/arp_scan_$DATA.txt

echo -e "\n[✅] Scan finalizado."
echo "[+] Resultados:"
echo " - Nmap: ~/scan_logs/nmap_scan_$DATA.txt"
echo " - arp-scan: ~/scan_logs/arp_scan_$DATA.txt"

