#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

ficheiro_legivel "$argv[1]"
awk '
    /^POST / {n++; pedido=1; next}
    /^HTTP\// {pedido=0}
    pedido && tolower($1)=="content-length:" && $2 ~ /^[0-9]+\r?$/ {
        print "POST",n,"| Content-Length:",$2+0; vistos++; pedido=0
    }
    END {if (!vistos) {print "Sem POST com tamanho declarado."; exit 1}}
' < "$argv[1]" | guardar C1-http
verificar_fluxo $pipestatus
