"""Summarise the identical camera sweeps recorded by lany.gd (before/log, after/log)."""
import csv
import json
from math import ceil
from pathlib import Path
from statistics import mean
import sys


def report(before, after, out):
    with out.open("w", newline="", encoding="utf-8-sig") as file:
        csvout = csv.writer(file, delimiter=";", lineterminator="\n")
        csvout.writerow(["verze","stanoviste","prvni_ms","pruchod","smer","prumer_ms",
                         "p95_ms","max_ms","fps","static_MiB","draw_calls","uzly","snimky_ms"])
        for version, log in [("8.0.2", before), ("8.1.0", after)]:
            init, runs = {}, {}
            for line in log.read_text().splitlines():
                if line.startswith("INIT "):
                    _, name, value = line.split()
                    init[name] = int(value)
                if line.startswith("ROW "):
                    _, name, i, data = line.split(" ", 3)
                    rows = runs.setdefault(name, [])
                    assert int(i) == len(rows)
                    rows.append(json.loads(data))
            assert set(runs) == set(init) and (len(runs) == 14 or set(runs) == {"radky","stary_sad","les","kaskada"})
            for name, rows in runs.items():
                assert len(rows) == 6 and all(len(r[0]) == 12 for r in rows)
                for i in range(7):
                    view = rows if i == 6 else [rows[i]]
                    samples = sum([r[0] for r in view], [])
                    row = [version, name, init[name], i+1 if i < 6 else "celkem",
                           "oba" if i == 6 else ("zpět" if i % 2 else "tam"),
                           round(mean(samples),2), sorted(samples)[ceil(len(samples)*.95)-1],
                           max(samples), round(1000/mean(samples),2),
                           round(max(r[1] for r in view)/1048576,1),
                           int(max(r[2] for r in view)),max(r[3] for r in view)]
                    csvout.writerow(row + [" ".join(map(str, samples))])
                    if i == 6:
                        print(*row[:3], *row[5:])


if __name__ == "__main__":
    report(*map(Path,sys.argv[1:]))
