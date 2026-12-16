#!/usr/bin/env python3
"""Genera il diario di esempio: dati inventati, nessuno li ha vissuti.

Sempre lo stesso file, perche' il seme e' fisso.
Uso:  python3 Strumenti/diario_esempio.py
"""
import json
import random
from datetime import date, timedelta
from pathlib import Path

RADICE = Path(__file__).resolve().parent.parent
R = random.Random(7)
voci = [v for v in json.loads((RADICE / "Tratto/Resources/seed-ontologia.json").read_text())["ingredienti"]
        if v["terminiLegacy2020"]]
INIZIO, GIORNI = date(2026, 1, 5), 28
FASCE = [("Colazione", 8, .9), ("Spuntino_mattina", 11, .25), ("Pranzo", 13, .95),
         ("Spuntino_pomeriggio", 17, .4), ("Cena", 20, .95), ("Spuntino_cena", 22, .15)]

pasti, eventi = [], []
for g in range(GIORNI):
    giorno = INIZIO + timedelta(days=g)
    for fascia, _, quanto in FASCE:
        if R.random() < quanto:
            scelte = R.sample(voci, 1 if "Spuntino" in fascia else R.randint(2, 4))
            pasti.append({"giorno": giorno.isoformat(), "fascia": fascia,
                          "termini": [v["terminiLegacy2020"][0] for v in scelte],
                          "canonici": [v["id"] for v in scelte]})
    for ora in sorted(R.sample([7, 9, 14, 19], R.choice([1, 1, 1, 2]))):
        eventi.append({"quando": f"{giorno}T{ora:02d}:{R.choice([0, 15, 30, 45]):02d}:00",
                       "consistenza": float(R.choice([2, 3, 3, 4, 4, 4, 5])),
                       "fastidio": float(R.choice([0, 0, 0, 1, 1, 2, 3]))})

usati = {c for p in pasti for c in p["canonici"]}
fuori = {"versione": 1, "origine": "dati inventati da Strumenti/diario_esempio.py",
         "periodo": {"from": INIZIO.isoformat(), "to": (INIZIO + timedelta(days=GIORNI - 1)).isoformat(), "calendar_days": GIORNI},
         "conteggi": {"giorniDiCalendario": GIORNI, "giorniCoperti": len({p["giorno"] for p in pasti}), "pasti": len(pasti),
                      "eventi": len(eventi), "alimenti": len(usati), "condimenti": 0, "portate": 0},
         "qualita": [], "pasti": pasti, "eventi": eventi}
(RADICE / "Tratto/Resources/diario-esempio.json").write_text(json.dumps(fuori, ensure_ascii=False, indent=1) + "\n")
print(len(pasti), "pasti,", len(eventi), "eventi, inventati")
