#!/bin/bash
# ClawFetch - Movie downloader from rutor.info
# Usage: clawfetch <title> [-q quality] [-m max_size_gb]

set -e

QUALITY="1080p"
MAX_SIZE=20
TRANSMISSION_HOST="${TRANSMISSION_HOST:-localhost:9091}"

while [[ $# -gt 0 ]]; do
  case $1 in
    -q|--quality) QUALITY="$2"; shift 2 ;;
    -m|--max-size) MAX_SIZE="$2"; shift 2 ;;
    search) MODE="search"; shift ;;
    *) TITLE="$TITLE $1"; shift ;;
  esac
done

TITLE=$(echo "$TITLE" | xargs)
[ -z "$TITLE" ] && { echo "Usage: clawfetch <title> [-q 1080p] [-m 15]"; exit 1; }

# Search rutor.info
ENCODED=$(echo "$TITLE" | sed 's/ /%20/g')
HTML=$(curl -s --connect-timeout 15 --max-time 30 \
    "http://rutor.info/search/0/0/000/0/${ENCODED}" \
    -H "User-Agent: Mozilla/5.0")

# Extract magnet + metadata
MAGNET=$(echo "$HTML" | grep -oE 'magnet:\?xt=urn:btih:[a-z0-9]+' | head -1)
[ -z "$MAGNET" ] && { echo "❌ Not found"; exit 1; }

echo "✅ Found: $TITLE"

[ "$MODE" = "search" ] && exit 0

# Get Transmission session
SID=$(curl -sI "http://${TRANSMISSION_HOST}/transmission/rpc" 2>/dev/null | \
    grep -i "x-transmission-session-id" | awk '{print $2}' | tr -d '\r\n')

# Add torrent
curl -s "http://${TRANSMISSION_HOST}/transmission/rpc" \
  -H "X-Transmission-Session-Id: $SID" \
  -H "Content-Type: application/json" \
  --data-raw "{\"method\":\"torrent-add\",\"arguments\":{\"filename\":\"${MAGNET}\"}}" | \
  grep -q "torrent-added" && echo "🎬 Added to queue!" || echo "❌ Failed"
