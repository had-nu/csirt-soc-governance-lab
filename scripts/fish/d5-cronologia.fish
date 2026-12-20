#!/usr/bin/env fish
status dirname | read -l pasta
source "$pasta/_registo.fish"
or exit 1

verificar_sha $argv
awk '
    /Failed password/ {tipo="Falha SSH"}
    /Accepted / {tipo="Autenticação aceite"}
    /session opened/ {tipo="Sessão aberta"}
    /session closed/ {tipo="Sessão encerrada"}
    /sudo:/ {tipo="Uso de sudo"}
    /sudo:.*base64/ {tipo="sudo e referência a Base64"}
    /useradd.*new user/ {tipo="Criação de conta"}
    /sudo:.*usermod/ {tipo="Pedido de alteração de conta"}
    tipo!="" {print NR,$1,$2,$3,"|",tipo; tipo=""}
' < "$argv[1]" | guardar D5-cronologia
verificar_fluxo $pipestatus
