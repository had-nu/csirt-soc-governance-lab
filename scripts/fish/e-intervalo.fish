#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[2]
    echo 'Uso: e-intervalo.fish "AAAA-MM-DD HH:MM:SS" "AAAA-MM-DD HH:MM:SS"' >&2
    exit 2
end
for momento in $argv[1..2]
    string match -qr '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$' -- "$momento"
    or exit 2
end
date -u -d "$argv[1]" +%s | read -l inicio
or exit 2
date -u -d "$argv[2]" +%s | read -l fim
or exit 2
if test "$fim" -lt "$inicio"
    echo 'O fim deve ser posterior ou igual ao início.' >&2
    exit 2
end
math "$fim - $inicio" | read -l tempo
begin
    echo "Início UTC $argv[1]"
    echo "Fim UTC    $argv[2]"
    awk -v t="$tempo" 'BEGIN {printf "Intervalo %02d:%02d:%02d\n",int(t/3600),int(t/60)%60,t%60}'
end | guardar E-intervalo
verificar_fluxo $pipestatus
