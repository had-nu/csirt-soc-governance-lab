#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[1]; or not string match -qr '^[a-fA-F0-9]{64}$' -- "$argv[1]"
    echo 'Indica um SHA-256 de 64 algarismos hexadecimais.' >&2
    exit 2
end
string lower -- "$argv[1]" | read -l hash
begin
    date -u
    echo "SHA-256 $hash"
    echo "https://www.virustotal.com/gui/file/$hash"
end | guardar D2-virustotal
verificar_fluxo $pipestatus
