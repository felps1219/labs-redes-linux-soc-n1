#!/usr/bin/env bash
# Triagem rápida de um log de autenticação SSH (formato sshd do Linux).
# Uso: ./analise_auth_log.sh [arquivo_de_log] [limite_de_falhas]
set -euo pipefail

LOG="$(dirname "$0")/../logs_exemplo/auth_ficticio.log"
LIMITE=5
if [ $# -ge 1 ]; then LOG="$1"; fi
if [ $# -ge 2 ]; then LIMITE="$2"; fi

if [ ! -r "$LOG" ]; then
    echo "Erro: não foi possível ler o arquivo $LOG" >&2
    exit 1
fi

echo "== Resumo =="
# grep -c conta linhas; "|| true" evita encerrar o script quando o total é zero
echo "Falhas de login:  $(grep -c 'Failed password' "$LOG" || true)"
echo "Logins aceitos:   $(grep -c 'Accepted ' "$LOG" || true)"

echo
echo "== Falhas por IP de origem =="
# awk procura a palavra "from" e imprime o campo seguinte (o IP).
# sort agrupa iguais, uniq -c conta e sort -rn ordena do maior para o menor.
grep 'Failed password' "$LOG" \
    | awk '{for (i = 1; i < NF; i++) if ($i == "from") print $(i + 1)}' \
    | sort | uniq -c | sort -rn || true

echo
echo "== Usuários mais visados =="
# O usuário é o campo anterior a "from", inclusive em "invalid user".
grep 'Failed password' "$LOG" \
    | awk '{for (i = 2; i <= NF; i++) if ($i == "from") print $(i - 1)}' \
    | sort | uniq -c | sort -rn || true

echo
echo "== Alertas =="
# Sinaliza IPs com muitas falhas e IPs que falharam e depois entraram.
awk -v limite="$LIMITE" '
    { ip = ""; for (i = 1; i < NF; i++) if ($i == "from") ip = $(i + 1) }
    ip == "" { next }
    /Failed password/ { falhas[ip]++ }
    /Accepted / && falhas[ip] >= 3 {
        print "[CRITICO] " ip ": login aceito após " falhas[ip] " falhas"
    }
    END {
        for (ip in falhas)
            if (falhas[ip] >= limite)
                print "[ALTO] " ip ": " falhas[ip] " falhas (possível força bruta)"
    }
' "$LOG"
