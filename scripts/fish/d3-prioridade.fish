#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[3]
    echo 'Uso: d3-prioridade.fish kev.json nvd.json epss.json' >&2
    exit 2
end
for f in $argv[1..3]
    ficheiro_legivel "$f"
end
jq -esr '
    .[0] as $k | .[1] as $v | .[2] as $p
    | if length != 3 or ($k.cveID | type) != "string"
         or $k.cveID != $v.id or $k.cveID != $p.cve
         or ($k.cveID | test("^CVE-[0-9]{4}-[0-9]{4,}$") | not)
         or ($v.cvss | type) != "array" or ($v.cvss | length) == 0
         or $p.epss == null or $p.date == null or $k.dateAdded == null
      then error("Identificadores divergentes ou dados em falta")
      else
        ($p.epss | tonumber) as $valor
        | if $valor < 0 or $valor > 1 then error("EPSS inválido") else
            $k.cveID,
            "Entrada KEV: \($k.dateAdded)",
            ($v.cvss[] | "CVSS \(.version): \(.score)"),
            "EPSS em \($p.date): \(($valor*1000000 | round) / 10000)%"
          end
      end
' -- $argv[1..3] | guardar D3-prioridade
verificar_fluxo $pipestatus
