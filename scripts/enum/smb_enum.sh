#!/bin/bash
# DESC: Enumera compartilhamentos SMB abertos

read -p "Digite o IP ou rede (ex: 192.168.18.0/24): " alvo
nmap -p 445 --script=smb-enum-shares.nse,smb-enum-users.nse "$alvo"
