#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

verificar_sha $argv
awk '
    {s=tolower($0)}
    index(s,"base64") && index(s,"-d") && index(s,"| sh") {
        print "Linha", NR, "| correspondência textual"; n++
    }
    END {print "Total:",n+0}
' < "$argv[1]" | guardar C3-sigma
verificar_fluxo $pipestatus
