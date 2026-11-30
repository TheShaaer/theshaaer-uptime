#!/usr/bin/env bash
# Independent probe of the public site. Exit 0 = healthy, 1 = problem (details on stdout).
# Runs on GitHub-hosted runners, so it shares nothing with Vercel, the VPS or the owner's Mac.
set -u
URL="${TARGET_URL:-https://theshaaer.com/}"
KEYWORD="${EXPECT_KEYWORD:-Abdelrhman}"
HOST=$(printf '%s' "$URL" | sed -E 's#^https?://([^/:]+).*#\1#')
problems=()

# 1) HTTP: status, keyword, no redirect loops, bounded time. One retry to ride out a single blip.
probe() { curl -sS -L --max-redirs 3 -m 20 -o /tmp/body.html -w '%{http_code} %{time_total}' "$URL" 2>/tmp/curl.err; }
out=$(probe) || { sleep 10; out=$(probe) || out="000 0"; }
code=${out%% *}; secs=${out##* }
if [ "$code" != "200" ]; then problems+=("HTTP $code from $URL ($(head -c 120 /tmp/curl.err | tr '\n' ' '))"); 
elif ! grep -q -- "$KEYWORD" /tmp/body.html; then problems+=("HTTP 200 but expected text '$KEYWORD' is missing (wrong site or error page served?)"); fi
awk -v s="$secs" 'BEGIN{exit !(s>8)}' && problems+=("slow response: ${secs}s (limit 8s)")

# 2) Certificate: must validate and have at least 14 days left.
end=$(echo | timeout 15 openssl s_client -connect "$HOST:443" -servername "$HOST" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
if [ -z "$end" ]; then problems+=("could not read the TLS certificate of $HOST")
else
  days=$(( ($(date -d "$end" +%s) - $(date +%s)) / 86400 ))
  [ "$days" -lt 14 ] && problems+=("TLS certificate of $HOST expires in $days days")
fi

echo "target=$URL status=$code time=${secs}s cert_end=${end:-unknown}"
if [ ${#problems[@]} -gt 0 ]; then printf 'PROBLEM: %s\n' "${problems[@]}"; exit 1; fi
echo "OK"
