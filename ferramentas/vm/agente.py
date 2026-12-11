#!/usr/bin/env python3
# Roda um comando PowerShell na VM de teste pelo QEMU Guest Agent e mostra a saída:
#   python3 agente.py "Get-Service QEMU-GA"      ou      python3 agente.py @arquivo.ps1
import base64, json, socket, sys, time
SOCK = '/var/tmp/m3win-vm/qga.sock'

def chamar(cmd):
    s = socket.socket(socket.AF_UNIX); s.connect(SOCK); s.settimeout(30)
    s.sendall((json.dumps(cmd) + '\n').encode())
    buf = b''
    while not buf.endswith(b'\n'):
        buf += s.recv(65536)
    s.close()
    return json.loads(buf.decode().strip().splitlines()[-1])

script = open(sys.argv[1][1:], encoding="utf-8").read() if sys.argv[1].startswith("@") else sys.argv[1]
enc = base64.b64encode(script.encode('utf-16-le')).decode()
pid = chamar({'execute': 'guest-exec', 'arguments': {
    'path': 'powershell.exe', 'arg': ['-NoProfile', '-EncodedCommand', enc], 'capture-output': True}})['return']['pid']
for _ in range(240):
    r = chamar({'execute': 'guest-exec-status', 'arguments': {'pid': pid}})['return']
    if r.get('exited'):
        for k in ('out-data', 'err-data'):
            if r.get(k): print(base64.b64decode(r[k]).decode('utf-8', 'replace'))
        sys.exit(r.get('exitcode', 0))
    time.sleep(1)
print('tempo esgotado'); sys.exit(1)
