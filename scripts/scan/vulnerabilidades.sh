#!/bin/bash
# DESC: Detecta possíveis vulnerabilidades com scripts Nmap

read -p "IP do alvo: " ip
nmap -p- --script vuln "$ip"#!/bin/bash
