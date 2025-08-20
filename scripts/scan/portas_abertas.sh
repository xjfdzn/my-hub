#!/bin/bash
# DESC: Scan de portas TCP comuns de um alvo

read -p "Digite o IP do alvo: " ip
nmap -sS -T4 -F "$ip"
