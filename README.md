# CSIRT, SOC e Governance na prática

**Laboratório de cibersegurança defensiva**

No servidor do portal de consultas de um hospital fictício, uma origem acumulou 12 falhas de autenticação SSH em 23 segundos. Três segundos depois, conseguiu entrar numa conta administrativa. Quanto tempo teria o SOC para intervir se alertasse à quinta falha?

Com a regra proposta, o SOC teria recebido o primeiro alerta **18 segundos antes do acesso**. No cenário, passaram-se **6 h 15 min 57 s** desde a primeira falha até à escalada para o CSIRT.

Este projeto reúne a investigação desse incidente, uma avaliação independente da exposição pública de um banco fictício e o enquadramento dos controlos de segurança em Portugal. As organizações e o incidente são fictícios. Os dados publicados foram reduzidos e anonimizados.

[Reproduzir a análise SSH](#reproduzir-a-análise-ssh) · [Consultar os achados do banco](exemplos/exposicao.csv) · [Comandos Fish](scripts/fish/README.md) · [Ver as decisões propostas](#decisões-e-métricas)

## Reproduzir a análise SSH

Na raiz do repositório, com Python 3.9 ou posterior, executar o comando abaixo. O exemplo funciona sem ligação à rede e usa apenas a biblioteca padrão.

```console
python3 scripts/analisar_ssh.py
```

O [ficheiro de exemplo](exemplos/autenticacoes.csv) contém 16 eventos de autenticação e uma linha de escalada fornecida pelo cenário. O [programa](scripts/analisar_ssh.py) separa as origens e simula um alerta quando ocorrem cinco falhas da mesma origem em menos de 60 segundos. Um acesso bem-sucedido encerra a sequência dessa origem.

```text
Falhas SSH: 14
Origem A: 2 falhas
Origem B: 12 falhas
  Primeiro alerta simulado: 02:14:11
  Sucesso após o limiar: 02:14:29
Escalada do cenário: 08:30:00
Da primeira falha de B à escalada: 6:15:57
```

As duas falhas da origem A, seguidas de sucesso, são compatíveis com um erro de introdução da palavra-passe. A investigação da origem B ganhou prioridade pela frequência das tentativas, pelo acesso administrativo e pelo que aconteceu a seguir.

## Deteção e resposta: caso do hospital

O servidor investigado alojava o portal de marcação de consultas. A cronologia combina o registo de autenticação de 16 de dezembro com a hora de escalada indicada no cenário. O registo original omitia o ano e o fuso horário. O exercício adota 2026 e UTC.

| Hora UTC | Evidência ou simulação | Interpretação |
| --- | --- | --- |
| 02:14:03 | Primeira falha da origem B | Início do intervalo em análise |
| 02:14:11 | Quinta falha da mesma origem | A regra proposta teria gerado um alerta |
| 02:14:29 | Autenticação administrativa aceite | Acesso indevido confirmado no cenário |
| 02:15:40 | Comando privilegiado com conteúdo em Base64 | A linha corresponde aos critérios da regra Sigma estudada |
| 02:16:10–02:16:21 | Criação de uma conta e tentativa de lhe conceder privilégios | Possível persistência. A atribuição efetiva de privilégios ficou por confirmar |
| 02:17:05 | Encerramento da sessão SSH | A nova conta continuava a exigir investigação |
| 08:30:00 | Escalada do SOC para o CSIRT | Momento definido no cenário |

**Deteção.** A correlação de falhas SSH e a regra Sigma tratam de momentos diferentes. A primeira procura detetar tentativas de acesso. A segunda identifica uma linha de comando suspeita após a entrada. A análise confirmou a correspondência textual e a conversão para Splunk SPL. A execução num SIEM com telemetria de criação de processos ficou por validar.

**Preservação e triagem.** O SHA-256 do registo original coincidiu com o das duas cópias de trabalho. A descodificação da instrução no CyberChef limitou-se à leitura do conteúdo. O hash de ficheiro fornecido pelo cenário correspondia ao ficheiro de teste EICAR no VirusTotal. A amostra original não estava disponível para cálculo independente.

**Resposta proposta.** Preservar a evidência, coordenar o isolamento do servidor com os responsáveis pelo portal, suspender os acessos comprometidos e verificar a persistência antes do restauro. O exercício incluiu a preparação de uma comunicação inicial simulada, sem envio. A indisponibilidade do portal e a fuga de dados permaneceram por confirmar.

## Exposição externa: caso da banca

A análise limitou-se a fontes públicas passivas no âmbito autorizado. Não houve ligação aos serviços indexados nem testes de credenciais. O [registo resumido](exemplos/exposicao.csv) liga cada observação à sua limitação e à decisão proposta.

| Fonte | Resultado da recolha | Decisão |
| --- | --- | --- |
| DNS e correio | A consulta MX não apresentou resultados. SPF terminava em `~all` e DMARC indicava `p=none`. | Confirmar a utilização do domínio e os remetentes legítimos antes de alterar as políticas. |
| Certificate Transparency | O crt.sh devolveu um erro e, na repetição, uma lista vazia. O Cert Spotter identificou três emissões válidas à data. | Cruzar fontes e considerar os limites dos certificados com caráter universal (*wildcard*) ao inventariar subdomínios. |
| DNSdumpster e Shodan InternetDB | O mapeamento DNS foi complementado com dados por endereço. O InternetDB associava oito portas e 139 identificadores CVE ao IP consultado. | Validar a titularidade dos serviços, as versões e a necessidade de exposição com o inventário interno. |

Os **139 identificadores CVE** representam associações do índice. A sua aplicabilidade aos sistemas do banco ficou por demonstrar. A comparação adicional nas interfaces do Shodan e do Censys ficou fora dos resultados validados.

## Dos requisitos aos controlos

A análise de conformidade enquadrou o hospital como entidade essencial ao abrigo da [NIS2](https://eur-lex.europa.eu/legal-content/PT/TXT/?uri=CELEX:32022L2555) e do [regime português de cibersegurança](https://files.diariodarepublica.pt/1s/2025/12/23400/0000400068.pdf). Uma instituição de pagamentos distinta serviu de exemplo para a aplicação do [DORA](https://eur-lex.europa.eu/legal-content/PT/TXT/?uri=CELEX:32022R2554).

O mapeamento de controlos cruzou os [CIS Controls v8.1](https://www.cisecurity.org/controls/cis-controls-list), o [NIST CSF 2.0](https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.29.pdf) e o [referencial nacional](https://www.cncs.gov.pt/pt/regulamento-do-regime-juridico/quadro-nacional-de-referencia/). O objetivo foi identificar uma prova concreta para cada medida, desde a cobertura de autenticação multifator até ao resultado de um teste de recuperação. A análise incluiu também fornecedores, vulnerabilidades, monitorização e resposta a incidentes.

## Validações complementares

- **Tráfego próprio.** O primeiro pedido HTTP do navegador tinha corpo vazio. A repetição com curl e credenciais fictícias produziu 29 bytes legíveis no Wireshark. A captura TLS disponível não permitiu confirmar a sessão HTTPS pretendida.
- **Segurança local.** O Lynis realizou 250 testes e apresentou um índice de 65/100. As prioridades para a máquina de laboratório com Garuda Linux (base Arch Linux) foram as atualizações, a centralização de registos e a proteção antimalware.
- **Palavras-passe.** Uma palavra-passe pública de teste constava de mais de 1,5 milhões de ocorrências no Pwned Passwords. O teste foi independente das duas organizações.
- **Vulnerabilidades.** Um exercício separado cruzou o catálogo CISA KEV com a gravidade publicada na NVD (CVSS 8,8) e a probabilidade estimada pelo FIRST EPSS (3,502% à data da consulta). A exploração já observada justificava dar prioridade à verificação das versões instaladas.

## Decisões e métricas

| Equipa | Decisão proposta para o hospital | Critério de sucesso num novo exercício |
| --- | --- | --- |
| Governance | Exigir autenticação multifator nas contas administrativas | 100% das contas administrativas protegidas |
| SOC | Correlacionar falhas SSH com o sucesso subsequente | Detetar e escalar em menos de 5 minutos |
| CSIRT | Ensaiar a contenção e o restauro do portal | Recuperar em menos de 60 minutos e validar a integridade |

O exercício chama **MTTD** ao intervalo entre a primeira tentativa falhada da origem B e a escalada. Trata-se de uma medição de um único incidente simulado. As metas da tabela continuam por testar.

---

A recolha local utilizou Fish, dig, curl, jq e ferramentas GNU. A reprodução em Python usa apenas horários, rótulos de origem, tipos de evento e a indicação da fonte.

## Comandos Fish para outras investigações

O [guia de comandos Fish](scripts/fish/README.md) reúne 16 scripts por tarefa. Permitem preservar uma cópia, verificar a integridade, resumir eventos e comparar fontes. Cada execução apresenta os resultados no terminal e guarda a saída em `registo/` com hora UTC. Este exemplo funciona sem os ficheiros privados.

```fish
fish scripts/fish/e-intervalo.fish '2026-12-16 02:14:03' '2026-12-16 08:30:00'
```

O enunciado, o relatório integral, as capturas, os registos brutos e os scripts de recolha com identificadores do laboratório ficam no ambiente privado. Os dois conjuntos de dados em `exemplos/` contêm apenas os elementos necessários para discutir as decisões e reproduzir o cálculo.
