#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[1]
    echo 'Uso: b4-resumo.fish resposta.json [...]' >&2
    exit 2
end
for f in $argv
    ficheiro_legivel "$f"
end
jq -esr '
    if length == 0 then error("Sem respostas") else . end
    | to_entries[]
    | .key as $n | .value
    | if (.ports | type) != "array" or (.vulns | type) != "array" then error("Resposta incompleta") else . end
    | if (all(.ports[]; type == "number") and all(.vulns[]; test("^CVE-[0-9]{4}-[0-9]{4,}$")) and all((.tags // [])[]; test("^[A-Za-z0-9 _.+-]+$"))) then . else error("Campos inesperados") end
    | (.vulns | unique | sort) as $c
    | "Registo \($n+1)",
      "Portas: \(.ports | unique | sort | join(", "))",
      "Etiquetas: \((.tags // []) | unique | sort | join(", "))",
      "CVE únicas: \($c | length)",
      (range(0; $c|length; 3) as $i | $c[$i:$i+3] | join("    ")), ""
' -- $argv | guardar B4-resumo
verificar_fluxo $pipestatus
