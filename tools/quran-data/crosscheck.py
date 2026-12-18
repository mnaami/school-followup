#!/usr/bin/env python3
"""Cross-check the committed Warsh data against independent sources that are NOT committed.

Stdlib only; never executes anything from the inputs. Usage (fetch the inputs first, see README.md):

    python3 -I tools/quran-data/crosscheck.py \
        --kfgqpc  <dir>/warsh_kfgqpc_v2-1.json \
        --kfg-hizb <dir>/warsh_hizb.json \
        --athman  <dir>/quran_athman.sql

Prints agreement/disagreement; exits 0 (it reports, it does not gate the build).
"""
import argparse
import collections
import json
import re
from pathlib import Path

QURAN = Path(__file__).resolve().parents[2] / "backend" / "src" / "main" / "resources" / "quran" / "warsh"
MARKER = "\u06de"  # ۞ ARABIC START OF RUB EL HIZB, used as the thumn marker


def load_committed():
    counts = {}
    for line in (QURAN / "surah_ayahs.csv").read_text(encoding="utf-8").splitlines()[1:]:
        s, c = line.split(",")
        counts[int(s)] = int(c)
    div = collections.defaultdict(list)
    for line in (QURAN / "divisions.csv").read_text(encoding="utf-8").splitlines()[1:]:
        kind, n, s, a = line.split(",")
        div[kind].append((int(n), int(s), int(a)))
    return counts, div


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--kfgqpc", required=True)
    p.add_argument("--kfg-hizb", required=True)
    p.add_argument("--athman", required=True)
    args = p.parse_args()
    counts, div = load_committed()
    thumn = div["THUMN"]

    # 1. KFGQPC Warsh v2.1: ayah counts and ۞ positions inside the ayah text.
    kfg = json.loads(Path(args.kfgqpc).read_text(encoding="utf-8"))
    kcounts = collections.Counter(r["sura_no"] for r in kfg)
    diff = {s: (counts[s], kcounts[s]) for s in counts if counts[s] != kcounts[s]}
    print(f"[ayah counts] KFGQPC total {sum(kcounts.values())}; surahs differing from committed: {diff or 'none'}")
    markers = []
    for r in kfg:
        text = r["aya_text"]
        for m in re.finditer(MARKER, text):
            markers.append((r["sura_no"], r["aya_no"], m.start() > 1))
    kset = {(s, a) for s, a, _ in markers}
    surah_start = [(n, s, a) for n, s, a in thumn if a == 1]
    inner = [(n, s, a) for n, s, a in thumn if a != 1]
    agree = [(n, s, a) for n, s, a in inner if (s, a) in kset]
    ours_only = [(n, s, a) for n, s, a in inner if (s, a) not in kset]
    tset = {(s, a) for _, s, a in thumn}
    kfg_only = sorted(k for k in kset if k not in tset)
    print(f"[thumn vs KFGQPC ۞] KFGQPC markers: {len(markers)} "
          f"(mid-ayah: {sum(1 for m in markers if m[2])}); committed thumns at surah starts "
          f"(KFGQPC prints no ۞ there): {len(surah_start)}")
    print(f"  non-surah-start thumns agreeing: {len(agree)}/{len(inner)}")
    print(f"  committed only: {[(n, f'{s}:{a}') for n, s, a in ours_only]}")
    print(f"  KFGQPC only:    {[f'{s}:{a}' for s, a in kfg_only]}")
    print(f"  KFGQPC mid-ayah markers: {[f'{s}:{a}' for s, a, mid in markers if mid]}")

    # 2. KFGQPC-derived hizb list (radouane-saddiki/Quran data/warsh_hizb.json).
    kh = json.loads(Path(args.kfg_hizb).read_text(encoding="utf-8"))
    khs = [(h["hizb"], h["surah"], h["verse"]) for h in kh]
    hd = [(a, b) for a, b in zip(div["HIZB"], khs) if a != b]
    print(f"[hizb vs warsh_hizb.json] {len(khs)} rows; disagreements: {hd or 'none'}")

    # 3. hizbs-warsh-dataset quran_athman.sql (480 thumn starts).
    rows = re.findall(r"VALUES \((\d+),(\d+),", Path(args.athman).read_text(encoding="utf-8"))
    ath = [(int(s), int(a)) for s, a in rows]
    ad = [(n, f"{s}:{a}", f"{ath[n - 1][0]}:{ath[n - 1][1]}") for n, s, a in thumn if (s, a) != ath[n - 1]]
    print(f"[thumn vs quran_athman.sql] {len(ath)} rows; disagreements (thumn, committed, athman): {ad or 'none'}")

    # 4. KFGQPC per-ayah juz' field vs committed JUZ starts.
    kj = {}
    for r in kfg:
        kj.setdefault(r["jozz"], (r["sura_no"], r["aya_no"]))
    jd = [(n, f"{s}:{a}", "%d:%d" % kj[n]) for n, s, a in div["JUZ"] if kj.get(n) != (s, a)]
    print(f"[juz vs KFGQPC jozz field] disagreements (juz, committed, KFGQPC): {jd or 'none'}")


if __name__ == "__main__":
    main()
