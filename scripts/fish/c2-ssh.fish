#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

verificar_sha $argv
set log "$argv[1]"
begin
    date -u
    echo "SHA-256 $sha"
    echo 'Falhas SSH'
    grep -c 'Failed password' < "$log"
end | guardar C2-falhas
set -l rc $pipestatus
if test "$rc[1]" -gt 1; or test "$rc[2]" -ne 0
    exit 1
end
awk '/Failed password/ {for(i=1;i<NF;i++) if($i=="from") print $(i+1)}' < "$log" | sort | uniq -c | sort -nr | guardar C2-origens
verificar_fluxo $pipestatus
awk '/Accepted / { print NR,$1,$2,$3,"SSH aceite" }' < "$log" | guardar C2-aceites
verificar_fluxo $pipestatus
awk '/sudo:|useradd/ { print NR,$1,$2,$3,($0 ~ /useradd/ ? "useradd" : "sudo") }' < "$log" | guardar C2-privilegios
verificar_fluxo $pipestatus
