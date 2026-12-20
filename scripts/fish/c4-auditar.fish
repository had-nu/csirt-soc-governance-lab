#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not type -q lynis
    echo 'O Lynis não está instalado.' >&2
    exit 2
end
lynis audit system --quick --no-colors 2>&1 | guardar C4-lynis
verificar_fluxo $pipestatus
