#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

verificar_sha $argv
mkdir -p evidencias
or exit 1
set copia "evidencias/D4-copia_"$ts"_"$fish_pid".log"
if test -e "$copia"; or test -L "$copia"
    echo 'A cópia já existe.' >&2
    exit 1
end
cp -n -- "$argv[1]" "$copia"
or exit 1
set original "$sha"
verificar_sha "$copia" "$original"
cmp -s -- "$argv[1]" "$copia"
or exit 1
begin
    date -u
    echo "SHA-256 original $original"
    echo "SHA-256 cópia    $sha"
    echo "Original e cópia idênticos"
    echo "$copia"
end | guardar D4-integridade
verificar_fluxo $pipestatus
