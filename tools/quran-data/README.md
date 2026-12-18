# tools/quran-data

Builds the Quran reference CSV files in `backend/src/main/resources/quran/` from pinned raw inputs.
Provenance, licences, cross-checks and the boundaries still to verify by hand are in
[`docs/quran-data.md`](../../docs/quran-data.md).

## Regenerate / verify

Always run Python in isolated mode (`-I`), from any directory:

```bash
python3 -I tools/quran-data/build_csv.py          # rewrite the five CSV files
python3 -I tools/quran-data/build_csv.py --check  # fail unless committed CSVs match byte for byte
```

`build_csv.py` uses the standard library only. It refuses to run if an input's SHA-256 differs from the
value pinned in the script, and exits non-zero if any invariant fails (114 surahs; Warsh 6214 / Hafs 6236
ayahs; Al-Fatiha 7, Al-Baqara 285 / 286; JUZ 30, HIZB 60, THUMN 480 / RUB 240 numbered 1..N from 1:1 in
strictly increasing order; every JUZ start is a HIZB start and every HIZB start is a THUMN / RUB start;
Hafs juz' 2 at 2:142; juz' 30 at 78:1).

## Committed inputs (`sources/`)

| File | What | Licence |
|---|---|---|
| `tanzil/quran-data.xml` | Tanzil Quran metadata v1.0 (Hafs): surahs, ayah counts, juz' starts, 240 hizb-quarter starts | CC BY (`license="cc-by"` in the file) |
| `muhammadi/eighths.json` | 480 Warsh thumn starts, Moroccan Muhammadi mushaf (ma-mushaf-muhammadi-data v1.0.0) | CC BY 4.0 |
| `muhammadi/surahs.json` | Warsh (Madani-akhir, 6214) ayah count per surah, same dataset | CC BY 4.0 |
| `muhammadi/LICENSE`, `VERSION.json`, `SOURCES.md` | Licence, version and upstream provenance notes, kept with the data for attribution | CC BY 4.0 |

Download URLs (retrieved 2026-12-18):

- https://tanzil.net/res/text/metadata/quran-data.xml
- https://raw.githubusercontent.com/smartmaker-devs/nuralhifz-data/09ccb3847e390458cca562e2ac27c0c9f11d9712/data/eighths.json
  (byte-identical to `ELAHMADI/ma-mushaf-muhammadi-data` at `30e49e3d`)
- same commit: `data/surahs.json`, `LICENSE`, `data/VERSION.json`, `docs/SOURCES.md`

## Cross-check inputs (not committed)

`crosscheck.py` compares the committed Warsh CSVs with independent sources. These inputs are not committed
(the KFGQPC text's redistribution terms are not clear; the other two are only used for comparison). Fetch them
into an empty scratch directory and check the hashes before use:

| File | URL | SHA-256 |
|---|---|---|
| `warsh_kfgqpc_v2-1.json` | https://raw.githubusercontent.com/radouane-saddiki/Quran/0e78f3e656a3d98bd3733be6345ace9ac82fd39d/data/warsh_kfgqpc_v2-1.json | `c6017e688cc599d88f6fdb1a19cafc9c51d024b3530955f1a878f17d26b9bcbc` |
| `warsh_hizb.json` | https://raw.githubusercontent.com/radouane-saddiki/Quran/6d917b5e7d72f74d3da49b72d9d3c3e6275dbf4a/data/warsh_hizb.json | `8babd50fdd9b3ecde2245b48a55016dfaf06f46c744ac560dd889c762df0b908` |
| `quran_athman.sql` | https://raw.githubusercontent.com/redaDevCraft/hizbs-warsh-dataset/07f7fa2b655af7084c5e7fd50d7bddca6af1773f/data/full_coran/quran_athman.sql | `1555a46b7b8eb5460d2002ab18de61af6a891ac2679a88cafcc9ff02a0884748` |

```bash
D=$(mktemp -d)
curl -sSL -o "$D/warsh_kfgqpc_v2-1.json" <url>   # etc.
shasum -a 256 "$D"/*
python3 -I tools/quran-data/crosscheck.py --kfgqpc "$D/warsh_kfgqpc_v2-1.json" \
    --kfg-hizb "$D/warsh_hizb.json" --athman "$D/quran_athman.sql"
```

Never execute anything from downloaded files; the scripts only parse them as data.
