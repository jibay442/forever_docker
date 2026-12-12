# Patches applied to TrinityCore (forever branch)

Applied in name order right after the `git clone` (see the Dockerfile). The build stops if a patch no longer
applies: either it was merged into the branch (delete it) or it needs updating.

The three earlier fixes (surname handling and the 70425+ party invite layout, the 5-byte
`CMSG_SEND_CONTACT_LIST`, and 360 action bar slots) are all in the forever branch now, so their patches
were removed. The ones below are server-data fixes not yet upstream:

| File | What it fixes |
|---|---|
| `0005-warrior-base-abilities-trainer.patch` | Every warrior trainer was missing the base/rank-1 abilities (only ranks 2+ were imported), so rank chains (Sunder Armor) and single-rank skills (Taunt, Defensive Stance, Battle/Berserker Stance, Heroic Strike, Intercept) could never be trained. Adds the 11 missing abilities to every warrior trainer (those teaching Sunder Armor rank 2, spell 7405), `sql/custom/world/2026_12_11_00_…`, applied by the updater. Idempotent. |
| `0006-transmogrifier-org-gossip.patch` | The Orgrimmar transmogrifier (Mon'ye, creature 270582) had an empty gossip menu (2998113), so talking to it offered no "transmogrify" option and the window never opened. Copies the working transmog option from menu 44189 into it, `sql/custom/world/2026_12_11_01_…`, applied by the updater. Idempotent. |
