import logging
import sys
import time
import clingo
from pathlib import Path

class PGTypeChecker:

    def __init__(self, stats=False):
        self.elements = set()
        self.typing = dict()
        self.endpoints = dict()
        self.stats_enabled = stats
        self.times = {}
        args = ["0", "--enum-mode=brave"]
        if stats:
            args.append("--stats")
        self.ctl = clingo.Control(args)
        self.ctl.load("pg_types_checker.lp")

    def load_files(self, *files):
        for file in files:
            self.ctl.load(file)

    def add_facts(self, facts):
        self.ctl.add(facts)

    def solve(self):
        t0 = time.perf_counter()
        self.ctl.ground([("base", [])])
        t1 = time.perf_counter()
        self.ctl.solve(on_model=self.on_model)
        t2 = time.perf_counter()
        self.times = {"ground": t1 - t0, "solve": t2 - t1}

    def on_model(self, model):
        # brave mode: every new model contains more atoms, the last one is final
        self.typing = {}
        self.elements = set()
        self.endpoints = {}
        for sym in model.symbols(shown=True):
            if sym.name == "conf":
                element = str(sym.arguments[0])
                type_name = str(sym.arguments[1])
                self.typing.setdefault(element, []).append(type_name)
            elif sym.name in {"node", "edge"}:
                self.elements.add(str(sym.arguments[0]))
            elif sym.name in ("src", "tgt"):
                edge = str(sym.arguments[0])
                node = str(sym.arguments[1])
                self.endpoints.setdefault(edge, {})[sym.name] = node

    def format(self):
        rows = []
        # nodes first, then edges; each group sorted by id
        for element in sorted(self.elements, key=lambda e: (e in self.endpoints, e)):
            types = ", ".join(sorted(self.typing.get(element, []))) or "–"
            if element in self.endpoints:
                ends = f"{self.endpoints[element]['src']} -> {self.endpoints[element]['tgt']}"
            else:
                ends = ""
            rows.append((element, ends, types))

        header = ("element", "endpoints", "types")
        widths = [max(len(row[i]) for row in rows + [header]) for i in range(3)]

        lines = []
        for row in [header] + rows:
            lines.append("  ".join(cell.ljust(width) for cell, width in zip(row, widths)))
        lines.insert(1, "  ".join("-" * width for width in widths))
        return "\n".join(lines) + "\n"

    def stats(self):
        """Return the most important numbers as a dict (only meaningful with stats=True)."""
        s = self.ctl.statistics
        return {
            "ground time (s)": round(self.times["ground"], 3),
            "solve time (s)": round(self.times["solve"], 3),
            "models":   int(s["summary"]["models"]["enumerated"]),
            "rules": int(s["problem"]["lp"]["rules"]),
            "atoms": int(s["problem"]["lp"]["atoms"]),
        }

    def format_stats(self):
        return "\n".join(f"{key:<16} {value}" for key, value in self.stats().items()) + "\n"

    def save(self, path):
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        try:
            with open(path, "w") as f:
                f.write(self.to_string())
        except OSError as e:
            logging.error(f"could not write {path}: {e}")
            sys.exit(1)