#!/usr/bin/env bash
# Religa o shell do Quickshell se ele cair. Uma única instância (flock).
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/qs-watchdog-v2.lock"
flock -n 9 || exit 0

CFG="${qsConfig:-end4-pC}"
LOG="${XDG_STATE_HOME:-$HOME/.local/state}/qs-watchdog.log"
restarts=()   # timestamps dos últimos reinícios

sleep 15      # dá tempo do início normal da sessão
while true; do
    # conta instâncias reais pelo próprio quickshell (o nome do processo varia: qs / quickshell)
    if [ "$(qs -c "$CFG" list 2>/dev/null | grep -c '^Instance')" -eq 0 ]; then
        now=$(date +%s)
        # descarta reinícios com mais de 60s
        recent=(); for t in "${restarts[@]}"; do (( now - t < 60 )) && recent+=("$t"); done
        restarts=("${recent[@]}")
        if (( ${#restarts[@]} >= 5 )); then
            echo "$(date '+%F %T') crash em loop (5 em 60s), pausando 5 min" >> "$LOG"
            sleep 300; restarts=(); continue
        fi
        echo "$(date '+%F %T') shell '$CFG' não está rodando, reiniciando" >> "$LOG"
        setsid qs -c "$CFG" >/dev/null 2>&1 9>&- &
        restarts+=("$now")
        sleep 8
    fi
    sleep 3
done
