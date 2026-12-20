import csv
from collections import Counter, defaultdict, deque
from datetime import datetime, timedelta
from pathlib import Path

FICHEIRO = Path(__file__).resolve().parents[1] / "exemplos" / "autenticacoes.csv"
JANELA = timedelta(seconds=60)
LIMIAR = 5


def analisar(eventos):
    contagens = Counter()
    recentes = defaultdict(deque)
    primeira = {}
    alertas = {}
    acessos = {}
    escalada = None
    anterior = None

    for linha in eventos:
        hora = datetime.strptime(linha["hora_utc"], "%H:%M:%S")
        origem = linha["origem"]
        evento = linha["evento"]
        if anterior is not None and hora < anterior:
            raise ValueError("Os eventos devem estar por ordem cronológica.")
        anterior = hora

        if evento == "escalada" and linha["fonte"] == "cenario":
            if escalada is not None or origem:
                raise ValueError("É esperada uma única escalada, sem origem SSH.")
            escalada = hora
            continue
        if linha["fonte"] != "SSH" or not origem or escalada is not None:
            raise ValueError("É esperado um evento SSH com origem antes da escalada.")

        fila = recentes[origem]
        while fila and hora - fila[0] >= JANELA:
            fila.popleft()
        if evento == "falha":
            contagens[origem] += 1
            primeira.setdefault(origem, hora)
            fila.append(hora)
            if len(fila) >= LIMIAR:
                alertas.setdefault(origem, hora)
        elif evento == "sucesso":
            if len(fila) >= LIMIAR:
                acessos.setdefault(origem, hora)
            fila.clear()
        else:
            raise ValueError("Tipo de evento desconhecido.")

    if escalada is None:
        raise ValueError("Falta a hora de escalada do cenário.")
    return contagens, primeira, alertas, acessos, escalada


def main():
    with FICHEIRO.open(encoding="utf-8", newline="") as ficheiro:
        contagens, primeira, alertas, acessos, escalada = analisar(csv.DictReader(ficheiro))

    total = sum(contagens.values())
    print(f"Falhas SSH: {total}")
    for origem, numero in sorted(contagens.items()):
        print(f"Origem {origem}: {numero} falhas")
        if origem in alertas:
            print(f"  Primeiro alerta simulado: {alertas[origem]:%H:%M:%S}")
        if origem in acessos:
            print(f"  Sucesso após o limiar: {acessos[origem]:%H:%M:%S}")
    if len(acessos) == 1:
        origem = next(iter(acessos))
        print(f"Escalada do cenário: {escalada:%H:%M:%S}")
        print(f"Da primeira falha de {origem} à escalada: {escalada - primeira[origem]}")
    else:
        print("Sem uma origem única para calcular o intervalo até à escalada.")


if __name__ == "__main__":
    main()
