set -g umask 0077
set -gx LC_ALL C
date -u +%Y%m%d_%H%M%SZ | read -g ts
or exit 1
mkdir -p registo
or exit 1

function guardar --argument-names passo
    set -l destino "registo/$passo"_"$ts"_"$fish_pid.txt"
    printf '' >? "$destino"
    or return 1
    printf '%s\n' "$destino" >&2
    tee -a -- "$destino"
    or return 1
    if not test -s "$destino"
        echo 'Sem saída nesta operação.' | tee -a -- "$destino" >&2
    end
end

function verificar_fluxo
    for codigo in $argv
        if test "$codigo" != 0
            echo 'Processamento incompleto. Rever a entrada e o registo.' >&2
            exit 1
        end
    end
end

function ficheiro_legivel
    if not set -q argv[1]; or not test -f "$argv[1]"; or not test -r "$argv[1]"
        echo 'Indica um ficheiro local legível.' >&2
        exit 2
    end
end

function verificar_sha
    ficheiro_legivel "$argv[1]"
    sha256sum < "$argv[1]" | read -l soma resto
    if not string match -qr '^[0-9a-f]{64}$' -- "$soma"
        echo 'Não foi possível calcular SHA-256.' >&2
        exit 1
    end
    if set -q argv[2]
        string lower -- "$argv[2]" | read -l esperado
        if test "$soma" != "$esperado"
            echo 'SHA-256 diferente da referência. Análise interrompida.' >&2
            exit 1
        end
    end
    set -g sha "$soma"
end
