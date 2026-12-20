#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

ficheiro_legivel "$argv[1]"
awk '
    /ocorrências: *[0-9]+/ {print "Ocorrências:", $NF; n++}
    /^AD6F6EB8508DD6A14CFA704BAD7F05F6FB1:[0-9]+/ {
        sub(/.*:/,""); sub(/\r$/,""); print "Ocorrências:",$0; n++
    }
    END {if (!n) {print "Sem correspondência no ficheiro."; exit 1}}
' < "$argv[1]" | guardar B6-ocorrencias
verificar_fluxo $pipestatus
