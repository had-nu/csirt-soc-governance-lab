#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

begin
    date -u
    fish --version
    for util in curl jq grep sha256sum git
        if type -q "$util"
            command "$util" --version | head -n 1
        end
    end
    if type -q dig
        dig -v
    end
    if type -q pacman
        pacman -Q wireshark-qt lynis
    end
end 2>&1 | guardar 00-ambiente
verificar_fluxo $pipestatus
