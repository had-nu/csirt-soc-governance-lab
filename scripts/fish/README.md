# Comandos Fish para investigação defensiva

[Voltar ao laboratório](../../README.md)

Estes scripts recuperam os comandos documentados no laboratório e adaptam os passos que só tinham resultados guardados. O arquivo original não incluía um histórico completo da shell. Os nomes de ficheiro e os argumentos foram normalizados para permitir a reutilização.

**Ambiente de teste** — Fish 4.0.2 em Linux com GNU Coreutils, grep, awk e jq. O laboratório original usou Fish 4.9.3. As rotinas de recolha por HTTP e de auditoria requerem, respetivamente, curl e Lynis.

## Começar sem dados privados

Executar a partir da raiz do projeto. Cada linha inicia o Fish explicitamente, mesmo se o terminal atual estiver em Bash.

```fish
fish scripts/fish/00-ambiente.fish
fish scripts/fish/e-intervalo.fish '2026-12-16 02:14:03' '2026-12-16 08:30:00'
```

O segundo comando devolve **06:15:57**. Aceita datas diferentes e intervalos superiores a um dia.

A pasta de trabalho recebe um ficheiro por extração em `registo/`, com o passo, a hora UTC e o identificador do processo. O [módulo comum](_registo.fish) gere a gravação, restringe as permissões e evita substituir ficheiros existentes. Manter os scripts juntos. Os ficheiros de entrada dos exemplos seguintes permanecem locais.

## Preservar e analisar um registo de autenticação

1. Colocar o original autorizado na pasta privada `evidencias/`. Se existir um SHA-256 de referência, indicá-lo como segundo argumento. O comando interrompe a operação se houver divergência.

```fish
fish scripts/fish/d4-preservar.fish evidencias/original.log
```

2. O resultado indica a cópia criada e o SHA-256. Numa sessão Fish, definir as variáveis com os valores verificados e usar a cópia nas análises seguintes.

```fish
set copia 'evidencias/NOME_DA_COPIA.log'
set sha 'SHA256_DE_REFERENCIA'
fish scripts/fish/c2-ssh.fish "$copia" "$sha"
fish scripts/fish/c3-sigma.fish "$copia" "$sha"
fish scripts/fish/d5-cronologia.fish "$copia" "$sha"
```

| Script | O que fica registado |
| --- | --- |
| [d4-preservar](d4-preservar.fish) | SHA-256 calculado antes da cópia, comparação com a referência quando fornecida, verificação do novo ficheiro e comparação byte a byte. |
| [c2-ssh](c2-ssh.fish) | Total de falhas, distribuição por origem, acessos aceites e eventos associados a privilégios, em quatro ficheiros. As origens permanecem no registo privado. |
| [c3-sigma](c3-sigma.fish) | Números de linha que contêm os três fragmentos da seleção. Esta comparação textual não reproduz a ingestão de eventos por um SIEM. |
| [d5-cronologia](d5-cronologia.fish) | Sequência dos tipos de evento reconhecidos, com os números de linha e os três primeiros campos de tempo do formato syslog do exercício. Mantém a ordem original. |
| [e-intervalo](e-intervalo.fish) | Diferença entre dois instantes UTC. A escolha dos instantes depende da definição da métrica. |

Os filtros pressupõem o formato de mensagens OpenSSH e syslog usado no exercício. Rever o formato antes de aplicar os filtros a outra fonte. Um hash calculado na primeira recolha permite detetar alterações posteriores. A origem do ficheiro exige documentação própria.

## Processar resultados guardados

Os exemplos usam textos ou JSON locais. O padrão de nomes pode ser ajustado aos ficheiros de cada caso. Ao repetir uma análise, fornecer apenas os ficheiros de entrada pretendidos.

| Tarefa | Comando de exemplo | Formato esperado |
| --- | --- | --- |
| Versões | [00-ambiente](00-ambiente.fish) | Lista versões das ferramentas locais disponíveis. |
| DNS | `fish scripts/fish/b1-dns.fish registo/B1-A_*.txt registo/B1-MX_*.txt registo/B1-SPF_*.txt registo/B1-DMARC_*.txt` | [Saídas abreviadas de dig](b1-dns.fish). As contagens referem-se aos registos reconhecidos. |
| Certificados | `fish scripts/fish/b2-ct.fish registo/B2-crtsh_*.txt` | [Histórico HTTP](b2-ct.fish) com linhas iniciadas por HTTP ou uma lista JSON de emissões Cert Spotter por ficheiro. A contagem é feita por ficheiro. |
| Exposição | `fish scripts/fish/b4-resumo.fish registo/B4-referencia_*.txt registo/B4-dominio_*.txt` | [Respostas JSON do InternetDB](b4-resumo.fish). Ordena as portas, as etiquetas e as CVE distintas em três colunas. |
| Palavra-passe de demonstração | `fish scripts/fish/b6-ocorrencias.fish registo/exemplo.txt` | [Contagem previamente guardada](b6-ocorrencias.fish) ou resposta do intervalo correspondente ao exemplo público da aula. Não introduzir palavras-passe. |
| Tráfego próprio | `fish scripts/fish/c1-http.fish evidencias/fluxo.txt` | [Fluxo HTTP em texto](c1-http.fish), exportado do Wireshark. Mostra o tamanho declarado dos POST e omite o corpo. |
| Auditoria local | `fish scripts/fish/c4-lynis.fish registo/auditoria.txt` | [Texto de uma auditoria Lynis](c4-lynis.fish) sem cores. Extrai o índice, as contagens e as recomendações selecionadas. |
| Indicador de ficheiro | `fish scripts/fish/d2-hash.fish "$sha_indicador"` | [SHA-256 de 64 caracteres hexadecimais](d2-hash.fish). Usar o indicador fornecido para o ficheiro em análise. Forma o endereço de consulta sem abrir o navegador nem enviar o ficheiro. |
| Prioridade | `fish scripts/fish/d3-prioridade.fish registo/kev.txt registo/nvd.txt registo/epss.txt` | [Três extratos JSON](d3-prioridade.fish) da mesma CVE, no formato gerado por D3. A validação rejeita identificadores divergentes. |

## Recolhas opcionais

Estes dois comandos têm efeitos específicos. Os testes de empacotamento simularam as ferramentas externas.

- [c4-auditar](c4-auditar.fish) inicia uma auditoria Lynis na máquina local com os privilégios do utilizador atual. Pode produzir informação sensível sobre a máquina. A auditoria completa do laboratório usou privilégios administrativos.
- [d3-fontes](d3-fontes.fish) consulta a cópia oficial do catálogo KEV mantida pela CISA, a NVD e a FIRST para um único identificador CVE. Requer acesso à rede. A data aplica-se apenas ao EPSS. As outras duas fontes refletem o estado no momento da nova consulta. O script interrompe a sequência se o catálogo consultado não tiver uma entrada única para a CVE.

```fish
fish scripts/fish/c4-auditar.fish
fish scripts/fish/d3-fontes.fish CVE-2026-152079 2026-12-19
```

Para comparar os três extratos de D3, usar os nomes devolvidos pelo comando no terminal. Em caso de erro, verificar o código de saída antes de considerar um ficheiro como evidência.

## Proveniência dos comandos

- **Recuperados e adaptados** — verificação de versões, marca temporal UTC, gravação com `tee`, contagem de falhas, ordenação por origem, resumo de CVE, auditoria Lynis, cálculo e comparação de SHA-256, consulta das três fontes de vulnerabilidades e numeração de eventos.
- **Reconstruídos a partir dos resultados** — resumo DNS, leitura dos estados HTTP e das emissões, extração da contagem de demonstração, comparação dos tamanhos de POST, deteção textual sem expor o comando original, validação do indicador e cálculo do intervalo.
- **Excluídos da versão pública** — dados de identificação, saídas brutas, comandos específicos do domínio de laboratório e conteúdo executável encontrado em evidências.
