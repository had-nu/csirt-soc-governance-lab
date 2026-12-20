#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

ficheiro_legivel "$argv[1]"
grep -E 'Hardening index|Tests +performed|Warnings \([0-9]+\)|Suggestions \([0-9]+\)|\[(KRNL-5830|PKGS-7312|LOGG-2154|HRDN-7230)\]' -- "$argv[1]" | guardar C4-resumo
verificar_fluxo $pipestatus
