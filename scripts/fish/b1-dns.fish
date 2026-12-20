#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[1]
    echo 'Uso: b1-dns.fish saida-dig.txt [...]' >&2
    exit 2
end
for f in $argv
    ficheiro_legivel "$f"
end
cat -- $argv | awk '
    /^Código de saída do dig = [1-9]/ {erros++}
    /^[0-9]+[.][0-9]+[.][0-9]+[.][0-9]+$/ {a++}
    /^[0-9]+[[:space:]]+[^ ]+[.]$/ {mx++}
    tolower($0) ~ /^"?v=spf1 / {spf++; if (tolower($0) ~ /~all"?$/) soft++}
    tolower($0) ~ /^"?v=dmarc1;/ {
        dmarc++
        if (tolower($0) ~ /;[[:space:]]*p=none([;"]|$)/) mon++
    }
    END {
        print "Respostas A:",a+0
        print "Respostas MX:",mx+0
        print "SPF:",spf+0,"| com ~all:",soft+0
        print "DMARC:",dmarc+0,"| com p=none:",mon+0
        print "Erros assinalados:",erros+0
        print "As contagens referem-se apenas aos textos fornecidos."
        if (erros || !NR) exit 1
    }
' | guardar B1-dns
verificar_fluxo $pipestatus
