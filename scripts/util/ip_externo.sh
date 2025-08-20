#!/bin/bash
# DESC: Mostra seu IP externo com ou sem proxychains

if command -v proxychains >/dev/null; then
  proxychains curl -s ifconfig.me
else
  curl -s ifconfig.me
fi
