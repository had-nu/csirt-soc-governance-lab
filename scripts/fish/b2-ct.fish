#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[1]
    echo 'Uso: b2-ct.fish resposta-crtsh.txt ou emissões.json [...]' >&2
    exit 2
end
for f in $argv
    ficheiro_legivel "$f"
end
function analisar_ct
    for f in $argv
        if grep -qE '^HTTP [0-9]{3}' -- "$f"
            awk '/^HTTP [0-9][0-9][0-9]/ {print "HTTP",$2} /^\[\]$/ {print "Lista vazia"}' < "$f"
        else
            jq -er '
                if type != "array" then error("Esperada uma lista JSON")
                elif length == 0 then "Lista vazia"
                elif all(.[]; .id != null and .issuer.friendly_name != null) then
                    unique_by(.id) | "Emissões distintas: \(length)",
                    (group_by(.issuer.friendly_name)[] | "\(.[0].issuer.friendly_name | @json): \(length)")
                else error("Faltam campos de emissão do Cert Spotter")
                end' < "$f"
            or return 1
        end
    end
end
analisar_ct $argv | guardar B2-ct
verificar_fluxo $pipestatus
