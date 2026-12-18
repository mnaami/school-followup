#!/usr/bin/env python3
"""Regenerate the Quran reference CSV files from the raw inputs in sources/.

Stdlib only. Run from anywhere (always with `python3 -I`):

    python3 -I tools/quran-data/build_csv.py          # write the CSV files
    python3 -I tools/quran-data/build_csv.py --check  # verify committed files match byte for byte

Inputs (see tools/quran-data/README.md and docs/quran-data.md for provenance):
  sources/tanzil/quran-data.xml     Tanzil metadata v1.0 (Hafs): surahs, ayah counts, juz', quarters
  sources/muhammadi/surahs.json     Warsh ayah counts (ma-mushaf-muhammadi-data v1.0.0)
  sources/muhammadi/eighths.json    480 Warsh thumn starts (ma-mushaf-muhammadi-data v1.0.0)

Outputs (under backend/src/main/resources/quran/):
  surahs.csv, warsh/surah_ayahs.csv, warsh/divisions.csv, hafs/surah_ayahs.csv, hafs/divisions.csv

The script validates the invariants the backend loader enforces and exits non-zero on failure.
"""
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCES = HERE / "sources"
OUT = HERE.parent.parent / "backend" / "src" / "main" / "resources" / "quran"

# Pinned checksums of the raw inputs. A changed input must be reviewed, not silently rebuilt.
SHA256 = {
    "tanzil/quran-data.xml": "8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a",
    "muhammadi/surahs.json": "97e61f99d5d136548908c994480362947666f3445b03e537bd0fb3f091b7e4ec",
    "muhammadi/eighths.json": "292106e7adf00ae7df9f2760fc75a52ae5359beaf72694e5013421dc05899c01",
}

REVELATION = {"Meccan": "MAKKI", "Medinan": "MADANI"}

# Anchors that must hold (from the task brief / printed mushafs).
TOTAL_AYAHS = {"warsh": 6214, "hafs": 6236}
DIVISION_COUNTS = {
    "warsh": {"JUZ": 30, "HIZB": 60, "THUMN": 480},
    "hafs": {"JUZ": 30, "HIZB": 60, "RUB": 240},
}
SMALL_KIND = {"warsh": "THUMN", "hafs": "RUB"}


class InvariantError(Exception):
    pass


def check(cond, msg):
    if not cond:
        raise InvariantError(msg)


def verify_checksums():
    for rel, expected in SHA256.items():
        actual = hashlib.sha256((SOURCES / rel).read_bytes()).hexdigest()
        check(actual == expected, f"checksum mismatch for sources/{rel}: {actual}")


def load_tanzil():
    root = ET.parse(SOURCES / "tanzil" / "quran-data.xml").getroot()
    suras = []
    for s in root.find("suras").findall("sura"):
        suras.append(
            {
                "number": int(s.get("index")),
                "name_ar": s.get("name").strip(),
                "name_latin": s.get("tname").strip(),
                "revelation": REVELATION[s.get("type")],
                "ayas": int(s.get("ayas")),
            }
        )
    juzs = [
        (int(j.get("index")), int(j.get("sura")), int(j.get("aya")))
        for j in root.find("juzs").findall("juz")
    ]
    quarters = [
        (int(q.get("index")), int(q.get("sura")), int(q.get("aya")))
        for q in root.find("hizbs").findall("quarter")
    ]
    return suras, juzs, quarters


def hafs_divisions(juzs, quarters):
    rows = [("JUZ", n, s, a) for n, s, a in juzs]
    # Tanzil lists 240 hizb quarters; every 4th quarter (1, 5, 9, ...) opens a hizb.
    rows += [("HIZB", (n - 1) // 4 + 1, s, a) for n, s, a in quarters if (n - 1) % 4 == 0]
    rows += [("RUB", n, s, a) for n, s, a in quarters]
    return rows


def load_warsh():
    surahs = json.loads((SOURCES / "muhammadi" / "surahs.json").read_text(encoding="utf-8"))
    counts = {s["number"]: s["verse_count"] for s in surahs}
    eighths = json.loads((SOURCES / "muhammadi" / "eighths.json").read_text(encoding="utf-8"))
    eighths.sort(key=lambda e: e["eighth_id"])
    rows = []
    for e in eighths:
        n, hizb, pos = e["eighth_id"], e["hizb"], e["pos_in_hizb"]
        check(n == (hizb - 1) * 8 + pos, f"eighth {n}: id does not match hizb {hizb} pos {pos}")
        # A thumn marked inside an ayah starts at the ayah containing the marker
        # (start.sura/start.aya is that ayah; start.char_offset > 0 marks the mid-ayah case).
        s, a = e["start"]["sura"], e["start"]["aya"]
        rows.append(("THUMN", n, s, a))
    hizbs = [("HIZB", (n - 1) // 8 + 1, s, a) for _, n, s, a in rows if (n - 1) % 8 == 0]
    # Maghrebi convention: one juz' = two ahzab, so juz' k starts with hizb 2k-1.
    juzs = [("JUZ", (n + 1) // 2, s, a) for _, n, s, a in hizbs if n % 2 == 1]
    return counts, juzs + hizbs + rows


def validate(riwaya, counts, divisions):
    check(sorted(counts) == list(range(1, 115)), f"{riwaya}: surah numbers are not 1..114")
    total = sum(counts.values())
    check(total == TOTAL_AYAHS[riwaya], f"{riwaya}: total ayahs {total} != {TOTAL_AYAHS[riwaya]}")
    check(counts[1] == 7, f"{riwaya}: Al-Fatiha has {counts[1]} ayahs, expected 7")
    check(counts[2] == {"warsh": 285, "hafs": 286}[riwaya], f"{riwaya}: Al-Baqara has {counts[2]} ayahs")

    by_kind = {}
    for kind, n, s, a in divisions:
        check(1 <= s <= 114 and 1 <= a <= counts[s], f"{riwaya} {kind} {n}: {s}:{a} is not a valid ayah")
        by_kind.setdefault(kind, []).append((n, s, a))
    check(set(by_kind) == set(DIVISION_COUNTS[riwaya]), f"{riwaya}: kinds {sorted(by_kind)}")
    starts = {}
    for kind, expected in DIVISION_COUNTS[riwaya].items():
        rows = by_kind[kind]
        check(len(rows) == expected, f"{riwaya} {kind}: {len(rows)} rows, expected {expected}")
        check([n for n, _, _ in rows] == list(range(1, expected + 1)), f"{riwaya} {kind}: numbers not 1..{expected}")
        check(rows[0][1:] == (1, 1), f"{riwaya} {kind} 1 does not start at 1:1")
        positions = [(s, a) for _, s, a in rows]
        check(all(p < q for p, q in zip(positions, positions[1:])), f"{riwaya} {kind}: starts not strictly increasing")
        starts[kind] = set(positions)
    small = SMALL_KIND[riwaya]
    check(starts["JUZ"] <= starts["HIZB"], f"{riwaya}: a JUZ start is not a HIZB start: {sorted(starts['JUZ'] - starts['HIZB'])}")
    check(starts["HIZB"] <= starts[small], f"{riwaya}: a HIZB start is not a {small} start: {sorted(starts['HIZB'] - starts[small])}")
    # Hizb k must be exactly the (8k-7)th thumn / (4k-3)th rub.
    per = 8 if small == "THUMN" else 4
    small_rows = by_kind[small]
    for n, s, a in by_kind["HIZB"]:
        check(small_rows[(n - 1) * per][1:] == (s, a), f"{riwaya}: HIZB {n} is not {small} {(n - 1) * per + 1}")
    for n, s, a in by_kind["JUZ"]:
        check(by_kind["HIZB"][(n - 1) * 2][1:] == (s, a), f"{riwaya}: JUZ {n} is not HIZB {2 * n - 1}")
    juz = {n: (s, a) for n, s, a in by_kind["JUZ"]}
    check(juz[30] == (78, 1), f"{riwaya}: JUZ 30 starts at {juz[30]}, expected 78:1")
    if riwaya == "hafs":
        check(juz[2] == (2, 142), f"hafs: JUZ 2 starts at {juz[2]}, expected 2:142")


def render(header, rows):
    lines = [",".join(header)] + [",".join(str(v) for v in row) for row in rows]
    return ("\n".join(lines) + "\n").encode("utf-8")


def build():
    verify_checksums()
    suras, juzs, quarters = load_tanzil()
    hafs_counts = {s["number"]: s["ayas"] for s in suras}
    hafs_div = hafs_divisions(juzs, quarters)
    warsh_counts, warsh_div = load_warsh()
    validate("hafs", hafs_counts, hafs_div)
    validate("warsh", warsh_counts, warsh_div)
    check(len(suras) == 114, "surahs.csv: expected 114 surahs")
    for s in suras:
        check(s["name_ar"] and not s["name_ar"].startswith("سورة"), f"surah {s['number']}: bad name_ar")
        check("," not in s["name_ar"] + s["name_latin"], f"surah {s['number']}: comma in name")
    div_header = ("kind", "number", "start_surah", "start_ayah")
    ayah_header = ("surah_no", "ayah_count")
    return {
        "surahs.csv": render(
            ("number", "name_ar", "name_latin", "revelation"),
            [(s["number"], s["name_ar"], s["name_latin"], s["revelation"]) for s in suras],
        ),
        "warsh/surah_ayahs.csv": render(ayah_header, sorted(warsh_counts.items())),
        "warsh/divisions.csv": render(div_header, warsh_div),
        "hafs/surah_ayahs.csv": render(ayah_header, sorted(hafs_counts.items())),
        "hafs/divisions.csv": render(div_header, hafs_div),
    }


def main(argv):
    check_only = "--check" in argv
    try:
        outputs = build()
    except InvariantError as exc:
        print(f"INVARIANT FAILED: {exc}", file=sys.stderr)
        return 1
    print("invariants OK: 114 surahs; warsh 6214 ayahs, JUZ 30 / HIZB 60 / THUMN 480; "
          "hafs 6236 ayahs, JUZ 30 / HIZB 60 / RUB 240; nesting and anchors hold")
    mismatched = []
    for rel, data in outputs.items():
        path = OUT / rel
        if check_only:
            if not path.exists() or path.read_bytes() != data:
                mismatched.append(rel)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
            print(f"wrote {path.relative_to(HERE.parent.parent)}")
    if mismatched:
        print("committed CSV differs from regenerated output: " + ", ".join(mismatched), file=sys.stderr)
        return 1
    if check_only:
        print("committed CSV files match regenerated output byte for byte")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
