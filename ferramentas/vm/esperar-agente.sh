#!/usr/bin/env bash
# Espera o QEMU Guest Agent responder na VM de teste (modo VirtIO). Sai também se a VM pausar.
#   esperar-agente.sh [minutos]
VM=/var/tmp/m3win-vm
fim=$(( $(date +%s) + ${1:-40} * 60 ))
while (( $(date +%s) < fim )); do
    st=$({ echo "info status"; sleep 1; } | socat - UNIX-CONNECT:$VM/monitor.sock 2>/dev/null | tr -d '\r' | grep -a 'VM status' | tail -1)
    if [[ $st == *paused* || $st == *internal-error* ]]; then echo "VM PAUSADA: $st"; exit 2; fi
    r=$( { echo '{"execute":"guest-ping"}'; sleep 2; } | timeout 5 socat - UNIX-CONNECT:$VM/qga.sock 2>/dev/null )
    if [[ $r == *return* ]]; then echo "agente respondeu: $r"; exit 0; fi
    sleep 20
done
echo "tempo esgotado sem resposta do agente"; exit 1
