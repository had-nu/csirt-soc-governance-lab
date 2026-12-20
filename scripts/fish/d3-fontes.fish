#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

if not set -q argv[2]; or not string match -qr '^CVE-[0-9]{4}-[0-9]{4,}$' -- "$argv[1]"
    echo 'Uso: d3-fontes.fish CVE-AAAA-NNNN AAAA-MM-DD' >&2
    exit 2
end
set cve "$argv[1]"
set dia "$argv[2]"
string match -qr '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' -- "$dia"
and date -u -d "$dia" +%F >/dev/null
or exit 2

curl -q -fsS --max-time 60 'https://raw.githubusercontent.com/cisagov/kev-data/main/known_exploited_vulnerabilities.json' | jq -e --arg id "$cve" '
    [.vulnerabilities[] | select(.cveID == $id) | {cveID, product, dateAdded, dueDate}]
    | if length == 1 then .[0] else error("Sem entrada única no KEV consultado") end
' | guardar D3-kev
verificar_fluxo $pipestatus

curl -q -fsS --max-time 45 "https://services.nvd.nist.gov/rest/json/cves/2.0?cveId=$cve" | jq -e --arg id "$cve" '
    .vulnerabilities[].cve | select(.id == $id)
    | {id, cvss: [.metrics | (.cvssMetricV40 // .cvssMetricV31 // .cvssMetricV30 // .cvssMetricV2 // [])[]
        | {source, version: .cvssData.version, score: .cvssData.baseScore, severity: (.cvssData.baseSeverity // .baseSeverity)}]}
' | guardar D3-nvd
verificar_fluxo $pipestatus

curl -q -fsS --max-time 45 "https://api.first.org/data/v1/epss?cve=$cve&date=$dia" | jq -e --arg id "$cve" --arg dia "$dia" '
    .data[] | select(.cve == $id and .date == $dia)
' | guardar D3-epss
verificar_fluxo $pipestatus
