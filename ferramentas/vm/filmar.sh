#!/usr/bin/env bash
# Captura a tela da VM de teste a cada segundo e guarda só as telas diferentes:
#   filmar.sh <pasta destino> [segundos]
VM=/var/tmp/m3win-vm
dest=${1:?pasta}; mkdir -p "$dest"
ult=""
for ((i = 0; i < ${2:-90}; i++)); do
    { echo "screendump $VM/f.png -f png"; sleep 0.6; } | socat - UNIX-CONNECT:$VM/monitor.sock >/dev/null
    s=$(md5sum < "$VM/f.png" | cut -c1-8)
    tam=$(stat -c %s "$VM/f.png")
    # muda só o giro do círculo: telas do mesmo tamanho (±400 bytes) contam como iguais
    if [[ -z $ult ]] || (( tam > ult + 400 || tam < ult - 400 )); then cp "$VM/f.png" "$dest/$(printf %03d $i)-$s.png"; ult=$tam; fi
    sleep 0.4
done
ls "$dest"
