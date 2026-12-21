# iLoveReset — Question Bank Roadmap & Expansion Batches

Tento dokument eviduje aktuálny stav po schémovej migrácii a rebalanse Matematiky, ako aj presné dávky, ktoré treba dogenerovať a fakticky overiť na dosiahnutie dlhodobého cieľa **1 300 – 1 500 aktívnych otázok bez Matematiky** pre každý jazyk.

## Validačný skript
```bash
# Kontrola kvality všetkých 13 jazykových súborov (duplicity, dĺžka, pomer ÁNO/NIE, grayZone, hasNegation)
python3 scripts/rebalance_and_validate_questions.py --validate
```

## Archivovaná matematika
Zložitá a prebytočná Matematika (1 156 – 1 204 položiek na jazyk, najmä L3 výpočty) je bezpečne archivovaná mimo app bundlu v `docs/archive/math_questions/questions_math_archive_<lang>.json`. V aktívnom bundli ostalo **200 ľahkých L1 otázok (100 ÁNO / 100 NIE)** a kategória `Matematika` je predvolene vypnutá.

## Dávky na ďalšie doplnenie a overenie (cieľ ~1 350 ne-matematických otázok / jazyk)

| Priorita | Kategória / Dávka | Aktuálne (SK/EN) | Cieľ | Chýba dogenerovať | Poznámka k overeniu |
|---|---|---:|---:|---:|---|
| **P0** | **Mýty & Telo / Ergonómia** (`bodyAndMyths`) | 36 | 250 | **+214** (L1/L2/L3 rovnomerne) | Zrak, spánok, krčná chrbtica, sedenie, dýchanie, mýty o ľudskom tele (prísne `verified`, bez medicínskych sľubov). |
| **P0** | **História a kultúra** (`history`) | 94 (L1:18, L2:18, L3:58) | 250 | **+156** (najmä L1/L2) | Globálne známe historické fakty a vynálezy, 50/50 ÁNO/NIE, 1-riadkové vysvetlenie <= 120 znakov. |
| **P1** | **Príroda** (`nature`) | 121 (L1:56, L2:41, L3:24) | 250 | **+129** (najmä L2/L3) | Biológia, živočíchy, ekológia, vesmírne javy v prírode. |
| **P1** | **Veda** (`science`) | 176 (L1:47, L2:47, L3:82) | 280 | **+104** (L1/L2) | Fyzika, chémia, technológie, astronómia + doplniť 42 chýbajúcich 1-riadkových vysvetlení pri starších `True` položkách. |
| **P2** | **História — chýbajúce vysvetlenia** | 65/94 s exp. | 94/94 | **29 vysvetlení** | Doplniť krátke 1-riadkové vysvetlenia k existujúcim `True` položkám v `history`. |
| **P2** | **Lokalizácia novej sady do zvyšných 11 jazykov** | len `sk`, `en` | 13 jazykov | Preklad `scripts/seed_curated_questions.json` do `cs, de, es, fr, it, pt, pl, ja, ko, zh-Hans, ar` | Po preklade znova spustiť `--validate`. |
