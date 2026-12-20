# Preparação e registo

## Ferramentas e versões

Ambiente: Arch Linux. Verificação local: 2026-12-17 22:18:08 (UTC).

| Passo | Ferramenta | Verificação | Versão ou estado |
|---|---|---|---|
| 0, B2, B4 | `curl` | `curl --version` | curl 8.24.0 (x86_64-pc-linux-gnu) libcurl/8.24.0 OpenSSL/4.1.1 zlib/1.4 brotli/1.2.1 zstd/1.6.0 libidn2/2.3.8 libpsl/0.21.5 libssh2/1.11.1 nghttp2/1.71.0 ngtcp2/1.26.0 nghttp3/1.19.0 mit-krb5/1.22.3 |
| 0, B1 (alternativa) | `nslookup` | `nslookup -version` | nslookup 9.20.31 |
| B1 (Linux) | `dig` | `dig -v` | DiG 9.20.31 |
| 0, A–D | Navegador | Menu Ajuda → Sobre | A confirmar manualmente |
| 0, B2 (opcional) | `jq` | `jq --version` | jq-1.8.2 |
| C1 (captura própria) | `wireshark` | `pacman -Q wireshark-qt` | wireshark-qt 5.0.0-1 (2026-12-17 22:22:52 UTC) |
| C2 | `grep` | `grep --version` | grep (GNU grep) 3.12-modified |
| B2, C2 (Coreutils: sort, uniq, wc) | `sort` | `sort --version` | sort (GNU coreutils) 9.12 |
| 0, C4 (em casa) | `lynis` | `pacman -Q lynis` | lynis 3.1.7-1 (2026-12-17 22:22:52 UTC) |
| C4 (privilégios para a auditoria) | `sudo` | `sudo -V` | Sudo versão 1.9.17p2 |
| D4 (integridade) | `sha256sum` | `sha256sum --version` | sha256sum (GNU coreutils) 9.12 |
| 0, D4 (data e hora) | `date` | `date --version` | date (GNU coreutils) 9.12 |
| Extra: shell | `fish` | `fish --version` | fish, versão 4.9.3 |
| Extra: versionamento | `git` | `git --version` | git version 2.56.1 |
| Extra: GitHub CLI | `gh` | `gh --version` | gh version 2.107.0 (2026-12-10) |
| Extra: exportação opcional | `pandoc` | `pandoc --version` | Não encontrado no PATH |

### Serviços web e fontes de referência

Registar URL e data no passo em que forem consultados. Anotar a versão de uma ferramenta ou edição de um documento quando a própria fonte a indicar.

| Passo | Serviço ou fonte |
|---|---|
| A1–A4 | EUR-Lex; Diário da República; CNCS/QNRCS; CIS Controls v8.1; NIST CSF 2.0 Reference Tool |
| B2–B3 | crt.sh; DNSdumpster |
| B4–B5 | Shodan InternetDB e CVEDB; Shodan e Censys (demonstração) |
| B6 | Have I Been Pwned / Pwned Passwords |
| C1–C3 | BadSSL (site de teste); MITRE ATT&CK; Sigma (formato de regra) e sigconverter.io (opcional) |
| C5 | SIEM a demonstrar pelo docente; produto não indicado |
| D2 | CyberChef; URLhaus; VirusTotal (consulta por hash) |
| D3 | CISA KEV; NIST NVD; FIRST EPSS |

As alternativas PowerShell são para Windows. Os comandos de resposta de D4 são ilustrativos e não foram executados.
