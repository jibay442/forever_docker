#!/bin/bash
# Extracts the game data (dbc, gt, cameras, maps, vmaps and optionally mmaps) from the WoW client
# mounted at /wow into /opt/trinitycore/data.
#   EXTRACT_MMAPS=1 also generates mmaps (long, ~1.6 GB; only needed with MMAP_PATHFINDING=1)
set -euo pipefail

WOW=/wow
OUT=/opt/trinitycore/data
BIN=/opt/trinitycore/bin
# Since client 1.60.1.70790 the Forever client is its own CASC product, wowf (_forever_). An install from before
# that (_classic_beta_) needs CASC_PRODUCT=wow_classic_beta.
PRODUCT="${CASC_PRODUCT:-wowf}"

if [ ! -f "$WOW/.build.info" ] || [ ! -d "$WOW/Data" ]; then
    echo "[extract] ERROR: $WOW must be the 'World of Warcraft' folder (with .build.info and Data). Check WOW_DIR in .env."
    exit 1
fi

cd "$OUT"
echo "[extract] === 1/3 mapextractor (dbc, gt, cameras, maps) - product $PRODUCT"
"$BIN/mapextractor" -i "$WOW" -o "$OUT" -p "$PRODUCT"
# mapextractor exits 0 even when it cannot open the CASC storage
if [ ! -d "$OUT/dbc" ] || [ ! -d "$OUT/maps" ]; then
    echo "[extract] ERROR: mapextractor produced no dbc/maps, see the messages above."
    exit 1
fi

echo "[extract] === 2/3 vmap4extractor"
rm -rf "$OUT/.work" && mkdir -p "$OUT/.work" && cd "$OUT/.work"
"$BIN/vmap4extractor" -d "$WOW" -p "$PRODUCT"

echo "[extract] === 3/3 vmap4assembler"
rm -rf "$OUT/vmaps" && mkdir -p "$OUT/vmaps"
"$BIN/vmap4assembler" Buildings "$OUT/vmaps"
[ -f "$OUT/vmaps/GameObjectModels.dtree" ] || { echo "[extract] ERROR: vmaps incomplete (no GameObjectModels.dtree)"; exit 1; }
cd "$OUT" && rm -rf "$OUT/.work"

if [ "${EXTRACT_MMAPS:-0}" = 1 ]; then
    echo "[extract] === mmaps_generator (long)"
    "$BIN/mmaps_generator" --threads "$(nproc)"
fi

echo "[extract] done:"
du -sh "$OUT"/* 2>/dev/null
