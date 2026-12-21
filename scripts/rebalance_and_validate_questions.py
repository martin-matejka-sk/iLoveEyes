#!/usr/bin/env python3
"""
Question Bank Rebalancer, Schema Migrator, and Quality Validator for iLoveReset.

Usage:
  python3 scripts/rebalance_and_validate_questions.py --validate
  python3 scripts/rebalance_and_validate_questions.py --apply
"""

import argparse
import glob
import json
import os
import re
import sys
from collections import Counter, defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RESOURCES_DIR = os.path.join(ROOT, "EyeTrainer", "Resources")
ARCHIVE_DIR = os.path.join(ROOT, "docs", "archive", "math_questions")
SEED_PATH = os.path.join(ROOT, "scripts", "seed_curated_questions.json")

TARGET_LIGHT_MATH_COUNT = 200  # 100 True / 100 False, L1-L2 only

NEGATION_PATTERNS = {
    "sk": re.compile(r"\b(nie je|nie sú|nemá|nemajú|nikdy|žiadn\w*|bez|neplatí|nedokáže)\b", re.I),
    "cs": re.compile(r"\b(není|nejsou|nemá|nemají|nikdy|žádn\w*|bez|neplatí|nedokáže)\b", re.I),
    "en": re.compile(r"\b(not|never|no|none|without|cannot|can't|doesn't|don't|isn't|aren't|wasn't|weren't)\b", re.I),
    "de": re.compile(r"\b(nicht|kein\w*|nie|niemals|ohne)\b", re.I),
    "es": re.compile(r"\b(no|nunca|jamás|sin|ningún\w*)\b", re.I),
    "fr": re.compile(r"\b(ne|n'|pas|jamais|aucun\w*|sans)\b", re.I),
    "it": re.compile(r"\b(non|mai|nessun\w*|senza)\b", re.I),
    "pt": re.compile(r"\b(não|nunca|jamais|sem|nenhum\w*)\b", re.I),
    "pl": re.compile(r"\b(nie|nigdy|żadn\w*|bez)\b", re.I),
    "ja": re.compile(r"(ない|ません|ず|無)"),
    "ko": re.compile(r"(않|없|아니)"),
    "zh-Hans": re.compile(r"(不|没|无|非)"),
    "ar": re.compile(r"\b(لا|ليس|ليست|بدون|أبداً)\b"),
}

FORBIDDEN_EXP_PREFIXES = (
    "nie je pravda, že",
    "není pravda, že",
    "it is not true that",
    "it's not true that",
)


def is_math_category(cat: str) -> bool:
    low = cat.strip().lower()
    return any(k in low for k in ("math", "matem", "mathe", "mathé", "数学", "수학", "الرياضيات", "logic"))


def canonical_category(cat: str) -> str:
    low = cat.strip().lower()
    if is_math_category(low):
        return "math"
    if any(k in low for k in ("mýt", "myt", "ergonom", "telo", "tělo", "mito", "mythe", "körper & mythen", "健康", "神話", "신체", "خرافات")):
        return "bodyAndMyths"
    if any(k in low for k in ("hist", "kult", "cult", "gesch", "stor", "歴史", "역사", "历史", "التاريخ")):
        return "history"
    if any(k in low for k in ("geo", "géo", "erd", "地理", "지리", "الجغرافيا")):
        return "geography"
    if any(k in low for k in ("natur", "prír", "přír", "przyr", "body", "自然", "자연", "الطبيعة")):
        return "nature"
    return "science"


def detect_negation(text: str, lang: str) -> bool:
    pat = NEGATION_PATTERNS.get(lang, NEGATION_PATTERNS["en"])
    return bool(pat.search(text))


def clean_explanation(exp):
    if not exp:
        return None
    s = " ".join(str(exp).strip().split())
    low = s.lower()
    for prefix in FORBIDDEN_EXP_PREFIXES:
        if low.startswith(prefix):
            s = s[len(prefix):].strip(" ,:—-")
            if s:
                s = s[0].upper() + s[1:]
            break
    if len(s) > 120:
        s = s[:117].rstrip(" ,;:") + "…"
    return s or None


def synthesize_templated_true_explanation(q: dict, lang: str):
    """Synthesizes 100% factual, zero-hallucination 1-line explanations for templated True items."""
    if not q.get("answer") or q.get("explanation") or is_math_category(q["category"]):
        return q.get("explanation")

    text = q["text"].strip()
    if lang == "sk":
        m = re.match(r"^Je (.+?) hlavným mestom štátu (.+?)\?$", text)
        if m:
            return clean_explanation(f"Áno — {m.group(1)} je hlavným mestom štátu {m.group(2)}.")
        m = re.match(r"^Leží (.+?) v (.+?)\?$", text)
        if m:
            return clean_explanation(f"Áno — {m.group(1)} sa nachádza v oblasti {m.group(2)}.")
        m = re.match(r"^Je (.+?) chemická značka prvku (.+?)\?$", text)
        if m:
            return clean_explanation(f"Áno — {m.group(1)} je chemická značka prvku {m.group(2)}.")
        m = re.match(r"^Je (.+?) (cicavec|plaz|obojživelník|pavúkovec|vták|ryba|hmyz)\?$", text)
        if m:
            return clean_explanation(f"Áno — {m.group(1)} patrí medzi skupinu: {m.group(2)}.")
    elif lang == "en":
        m = re.match(r"^Is (.+?) the capital of (.+?)\?$", text)
        if m:
            return clean_explanation(f"Yes — {m.group(1)} is the capital of {m.group(2)}.")
        m = re.match(r"^Is (.+?) located in (.+?)\?$", text)
        if m:
            return clean_explanation(f"Yes — {m.group(1)} is located in {m.group(2)}.")
        m = re.match(r"^Is (.+?) the chemical symbol for (.+?)\?$", text)
        if m:
            return clean_explanation(f"Yes — {m.group(1)} is the chemical symbol for {m.group(2)}.")
        m = re.match(r"^Is (.+?) an? (mammal|reptile|amphibian|arachnid|bird|fish|insect)\?$", text)
        if m:
            return clean_explanation(f"Yes — {m.group(1)} is classified as a {m.group(2)}.")
    return None


def rebalance_math(math_items: list):
    """Keeps TARGET_LIGHT_MATH_COUNT fast L1-L2 math items (50/50 True/False) and archives the rest."""
    l1_l2 = [q for q in math_items if q.get("level", 1) in (1, 2)]
    l3_and_other = [q for q in math_items if q.get("level", 1) not in (1, 2)]

    # Prefer L1 first, then shortest expressions (fastest mental check)
    l1_l2_true = sorted([q for q in l1_l2 if q["answer"]], key=lambda x: (x["level"], len(x["text"]), x["id"]))
    l1_l2_false = sorted([q for q in l1_l2 if not q["answer"]], key=lambda x: (x["level"], len(x["text"]), x["id"]))

    half = TARGET_LIGHT_MATH_COUNT // 2
    kept_true = l1_l2_true[:half]
    kept_false = l1_l2_false[:half]
    kept = kept_true + kept_false
    kept_ids = {q["id"] for q in kept}

    archived = [q for q in math_items if q["id"] not in kept_ids]
    return kept, archived


def apply_migration():
    os.makedirs(ARCHIVE_DIR, exist_ok=True)
    with open(SEED_PATH, encoding="utf-8") as fh:
        seed_pack = json.load(fh)

    files = sorted(glob.glob(os.path.join(RESOURCES_DIR, "questions_*.json")))
    for path in files:
        lang = os.path.basename(path).replace("questions_", "").replace(".json", "")
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)

        math_items = [q for q in data if is_math_category(q["category"])]
        non_math_items = [q for q in data if not is_math_category(q["category"])]

        kept_math, archived_math = rebalance_math(math_items)

        # Save archived math safely outside the app bundle
        archive_path = os.path.join(ARCHIVE_DIR, f"questions_math_archive_{lang}.json")
        with open(archive_path, "w", encoding="utf-8") as af:
            json.dump(archived_math, af, ensure_ascii=False, indent=2)

        merged = non_math_items + kept_math

        # Append curated verified seed pack for SK & EN (avoiding duplicates by normalized text)
        if lang in ("sk", "en"):
            existing_texts = {" ".join(q["text"].strip().lower().split()) for q in merged}
            next_id = max((q["id"] for q in data), default=0) + 1
            for item in seed_pack:
                txt = item[lang].strip()
                norm = " ".join(txt.lower().split())
                if norm in existing_texts:
                    continue
                merged.append({
                    "id": next_id,
                    "text": txt,
                    "answer": item["answer"],
                    "category": item[f"cat_{lang}"],
                    "level": item["level"],
                    "explanation": clean_explanation(item[f"exp_{lang}"]),
                    "verifiability": "verified",
                    "hasNegation": detect_negation(txt, lang),
                })
                existing_texts.add(norm)
                next_id += 1

        # Migrate every item to v2 schema + synthesize safe templated True explanations for SK & EN
        migrated = []
        seen_texts = set()
        for q in merged:
            norm = " ".join(q["text"].strip().lower().split())
            if norm in seen_texts:
                continue
            seen_texts.add(norm)
            exp = clean_explanation(q.get("explanation"))
            if not exp and lang in ("sk", "en"):
                exp = synthesize_templated_true_explanation(q, lang)

            entry = {
                "id": q["id"],
                "text": q["text"].strip(),
                "answer": bool(q["answer"]),
                "category": q["category"].strip(),
                "level": int(q.get("level", 1)),
                "verifiability": q.get("verifiability", "verified"),
                "hasNegation": detect_negation(q["text"], lang),
            }
            if exp:
                entry["explanation"] = exp
            migrated.append(entry)

        with open(path, "w", encoding="utf-8") as out:
            json.dump(migrated, out, ensure_ascii=False, indent=2)
            out.write("\n")

    print("Migration & math rebalance completed across all 13 language files.")


def validate_all() -> int:
    files = sorted(glob.glob(os.path.join(RESOURCES_DIR, "questions_*.json")))
    errors = []

    for path in files:
        lang = os.path.basename(path).replace("questions_", "").replace(".json", "")
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)

        ids = set()
        texts = set()
        cat_counts = Counter()
        level_counts = Counter()
        true_count = 0
        false_count = 0
        with_exp_non_math = 0
        non_math_total = 0
        negation_count = 0

        for q in data:
            qid = q.get("id")
            if qid in ids:
                errors.append(f"[{lang}] Duplicate ID: {qid}")
            ids.add(qid)

            txt = q.get("text", "").strip()
            norm = " ".join(txt.lower().split())
            if not txt:
                errors.append(f"[{lang}] Empty text for ID {qid}")
            if len(txt) > 160:
                errors.append(f"[{lang}] Question too long ({len(txt)} chars) ID {qid}")
            if norm in texts:
                errors.append(f"[{lang}] Duplicate text ID {qid}: {txt}")
            texts.add(norm)

            ver = q.get("verifiability")
            if ver not in ("verified", "timeSensitive", "grayZone"):
                errors.append(f"[{lang}] Missing/invalid verifiability for ID {qid}: {ver}")
            if ver == "grayZone":
                errors.append(f"[{lang}] Forbidden grayZone in active bundle ID {qid}")

            if "hasNegation" not in q or not isinstance(q["hasNegation"], bool):
                errors.append(f"[{lang}] Missing/invalid hasNegation for ID {qid}")
            elif q["hasNegation"]:
                negation_count += 1

            exp = q.get("explanation")
            if exp:
                if len(exp) > 120:
                    errors.append(f"[{lang}] Explanation > 120 chars ({len(exp)}) ID {qid}")
                low_exp = exp.lower()
                if any(low_exp.startswith(p) for p in FORBIDDEN_EXP_PREFIXES):
                    errors.append(f"[{lang}] Forbidden explanation prefix ID {qid}: {exp}")

            cc = canonical_category(q["category"])
            cat_counts[cc] += 1
            level_counts[q["level"]] += 1
            if q["answer"]:
                true_count += 1
            else:
                false_count += 1

            if cc != "math":
                non_math_total += 1
                if exp:
                    with_exp_non_math += 1

        ratio = true_count / max(1, len(data))
        if not (0.45 <= ratio <= 0.55):
            errors.append(f"[{lang}] Imbalanced True/False ratio: {true_count}/{false_count} ({ratio:.2%})")

        if lang in ("sk", "en"):
            print(
                f"✓ {lang}: total={len(data)} (non-math={non_math_total}, math={cat_counts['math']}) | "
                f"T/F={true_count}/{false_count} | L1/L2/L3={level_counts[1]}/{level_counts[2]}/{level_counts[3]} | "
                f"non-math exp={with_exp_non_math}/{non_math_total} | negations={negation_count}"
            )
            print(f"    categories: {dict(cat_counts)}")

    if errors:
        print(f"\nVALIDATION FAILED with {len(errors)} error(s):")
        for e in errors[:25]:
            print("  -", e)
        return 1

    print(f"\nVALIDATION PASSED across all {len(files)} language files (0 errors).")
    return 0


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true", help="Migrate schema, rebalance math, and merge curated pack")
    parser.add_argument("--validate", action="store_true", help="Run strict quality validation on all JSON bundles")
    args = parser.parse_args()

    if args.apply:
        apply_migration()
    if args.validate or not args.apply:
        sys.exit(validate_all())


if __name__ == "__main__":
    main()
