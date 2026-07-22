#!/usr/bin/env bash
# falgen.sh — minimales fal.ai-Queue-CLI, damit Coding-Agents (Kimi Code/Claude Code) Medien generieren können.
# Usage:   falgen.sh <model-id> '<json-payload>' [outdir]
#          falgen.sh --datauri <datei>            # lokale Bilddatei als data-URI ausgeben (für image_url)
# Beispiele:
#   falgen.sh fal-ai/nano-banana-2 '{"prompt":"minimal dark hero, abstract 3d shapes"}' assets
#   falgen.sh bytedance/seedance-2.0/fast/image-to-video '{"prompt":"slow cinematic push-in","image_url":"https://…"}' assets
set -euo pipefail

if [ "${1:-}" = "--datauri" ]; then
  FILE="${2:?datei fehlt}"
  MIME=$(file -b --mime-type "$FILE")
  printf 'data:%s;base64,%s\n' "$MIME" "$(base64 < "$FILE" | tr -d '\n')"
  exit 0
fi

MODEL="${1:?model-id fehlt}"; PAYLOAD="${2:?json-payload fehlt}"; OUTDIR="${3:-.}"
KEY="${FAL_KEY:-}"
if [ -z "$KEY" ]; then
  for F in ./.env "$HOME/.env"; do
    [ -f "$F" ] || continue
    V=$(grep -E '^#? *FAL_KEY=' "$F" | head -1 | cut -d= -f2- | tr -d ' "')
    [ -n "$V" ] && KEY="$V" && break
  done
fi
[ -n "$KEY" ] || { echo "FAL_KEY nicht gefunden (Umgebung, ./.env oder ~/.env)" >&2; exit 1; }
mkdir -p "$OUTDIR"

SUB=$(curl -sS -X POST "https://queue.fal.run/$MODEL" \
  -H "Authorization: Key $KEY" -H "Content-Type: application/json" -d "$PAYLOAD")

STATUS_URL=$(printf '%s' "$SUB" | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("status_url",""))')
RESP_URL=$(printf '%s' "$SUB" | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d.get("response_url",""))')
[ -n "$STATUS_URL" ] || { echo "Submit fehlgeschlagen: $SUB" >&2; exit 1; }
echo "queued: $STATUS_URL"

for i in $(seq 1 240); do
  S=$(curl -sS "$STATUS_URL" -H "Authorization: Key $KEY" | python3 -c 'import sys,json
try: print(json.load(sys.stdin).get("status","PENDING"))
except Exception: print("PENDING")' || echo PENDING)
  [ "$S" = "COMPLETED" ] && break
  [ "$S" = "FAILED" ] && { echo "Generierung FAILED" >&2; exit 1; }
  sleep 5
done
[ "$S" = "COMPLETED" ] || { echo "Timeout nach 20min (Status: $S)" >&2; exit 1; }

RESP=$(curl -sS "$RESP_URL" -H "Authorization: Key $KEY")
echo "$RESP" > "$OUTDIR/.falgen-last-response.json"
URLS=$(python3 - "$OUTDIR/.falgen-last-response.json" <<'EOF'
import sys, json, re
d = json.load(open(sys.argv[1])); urls = []
def walk(x):
    if isinstance(x, dict): [walk(v) for v in x.values()]
    elif isinstance(x, list): [walk(v) for v in x]
    elif isinstance(x, str) and x.startswith("http") and re.search(r"\.(mp4|webm|png|jpe?g|webp|gif)(\?|$)", x): urls.append(x)
walk(d)
print("\n".join(dict.fromkeys(urls)))
EOF
)
N=0
for U in $URLS; do
  N=$((N+1)); EXT="${U##*.}"; EXT="${EXT%%\?*}"
  F="$OUTDIR/fal-$(date +%H%M%S)-$N.$EXT"
  curl -sS -o "$F" "$U" && echo "saved: $F"
done
[ "$N" -gt 0 ] || { echo "keine Medien-URLs in der Antwort (siehe $OUTDIR/.falgen-last-response.json)" >&2; exit 1; }
