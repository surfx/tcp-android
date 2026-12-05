#!/bin/zsh

# Script para liberar as portas do servidor TCP no firewall ufw.
# Executa com privilégio (sudo) porque ufw requer root.
#
# Portas liberadas:
#   9876/tcp  - comunicação TCP (comandos do Android)
#   9875/udp  - discovery UDP (busca automática do servidor)

set -euo pipefail

echo "=== Verificando status do ufw ==="
if ! sudo ufw status | grep -q "Status: active"; then
    echo "ERRO: o ufw nao esta ativo. Ative-o com: sudo ufw enable"
    exit 1
fi

echo "=== Liberando porta TCP 9876 (comunicacao de comandos) ==="
sudo ufw allow 9876/tcp

echo "=== Liberando porta UDP 9875 (discovery broadcast) ==="
sudo ufw allow 9875/udp

echo "=== Aplicando regras ==="
sudo ufw reload

echo "=== Status final do ufw ==="
sudo ufw status verbose

echo "=== Pronto. As portas 9876/tcp e 9875/udp estao liberadas. ==="
