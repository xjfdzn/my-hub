#!/bin/bash
# DESC: Procura servidores VNC abertos na rede

read -p "Digite a faixa de rede (ex: 192.168.18.0/24): " rede
nmap -p 5900 --open --script vnc-info "$rede"
