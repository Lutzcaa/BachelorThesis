import json
import logging
import sys
from enum import StrEnum
from pathlib import Path

class PropTypes(StrEnum):
    """
    Enum of primitive types for property values supported by
    Neo4j and GQL/PG-Schema
    """
    BOOL = "boolean"
    DATE = "date"
    DURATION = "duration"
    FLOAT = "float"
    INT = "int"
    LOCALDATETIME = "localdatetime"
    LOCALTIME = "localtime"
    STRING = "string"
    ZONEDDATETIME = "zoneddatetime"
    ZONEDTIME = "zonedtime"


# key set of a Neo4j temporal object (browser JSON export) -> property type
KEYS_TO_TYPE = {
    frozenset({"year", "month", "day"}): PropTypes.DATE,
    frozenset({"months", "days", "seconds", "nanoseconds"}): PropTypes.DURATION,
    frozenset({"hour", "minute", "second", "nanosecond"}): PropTypes.LOCALTIME,
    frozenset({"year", "month", "day", "hour", "minute", "second", "nanosecond"}): PropTypes.LOCALDATETIME,
    frozenset({"hour", "minute", "second", "nanosecond", "timeZoneOffsetSeconds"}): PropTypes.ZONEDTIME,
    frozenset({"year", "month", "day", "hour", "minute", "second", "nanosecond",
               "timeZoneOffsetSeconds", "timeZoneId"}): PropTypes.ZONEDDATETIME,
}


def infer_type(value):
    """Python value from the JSON export -> PropTypes, or None if unsupported."""
    if isinstance(value, bool):          # bool before int: True is also an int
        return PropTypes.BOOL
    elif isinstance(value, int):
        return PropTypes.INT
    elif isinstance(value, float):
        return PropTypes.FLOAT
    elif isinstance(value, dict):
        return KEYS_TO_TYPE.get(frozenset(value.keys()))
    elif isinstance(value, str):
        return PropTypes.STRING
    return None


def quote(text):
    """Text -> clingo string term (escapes backslashes and double quotes)."""
    escaped = text.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def prop_clingo_fact(element_id, key, value):
    value_type = infer_type(value)
    if value_type is None:
        logging.warning(f"unsupported type for property {key} of {element_id}, skipped")
        return ""
    return f"val({element_id}, {quote(key)}, {value_type}). "


def label_clingo_fact(element_id, label):
    return f"label({element_id}, {quote(label)}). "


def endpoint_clingo_fact(element_id, endpoints):
    src = f"src({element_id}, {endpoints[0]}). "
    tgt = f"tgt({element_id}, {endpoints[1]}). "
    return src + tgt


class GraphConverter:
    """Converts results of a cypher query (in JSON format), for example from a neo4j database,
       into clingo facts that can be used by the PG-Types checker.

       Usage: load(...) one or more files, then to_string() or save(...).
       Facts are only generated at the end, so that dangling edges can be
       detected after all files have been loaded.
    """

    def __init__(self, node_prefix="n", edge_prefix="e"):
        self.node_prefix = node_prefix
        self.edge_prefix = edge_prefix
        self.nodes = dict()   # node id -> (labels, properties)
        self.edges = dict()   # edge id -> (label, endpoints, properties)

    # ---------- 1. collecting ----------
    def load_file(self, path):
        with open(path) as f:
            rows = json.load(f)
        for row in rows:
            for value in row.values():
                if not isinstance(value, dict):
                    continue
                if "start" in value and "end" in value:
                    element_id = self.make_id("e", value["identity"])
                    endpoints = [self.make_id("n", value["start"]), self.make_id("n", value["end"])]
                    self.add_edge(element_id, endpoints, value["type"], value["properties"])
                else:
                    element_id = self.make_id("n", value["identity"])
                    self.add_node(element_id, value["labels"], value["properties"])

    def load_files(self, *files):
        for path in files:
            try:
                self.load_file(path)
            except FileNotFoundError:
                logging.error(f"file not found: {path}")
                sys.exit(1)
            except OSError as e:
                logging.error(f"could not open {path}: {e}")
                sys.exit(1)
            

    def make_id(self, kind: str, raw_id: int):
        if kind == "n":
            return self.node_prefix + str(raw_id)
        return self.edge_prefix + str(raw_id)

    def add_node(self, element_id, labels, props):
        if element_id in self.nodes:
            return
        logging.debug(f"collecting node {element_id}")
        self.nodes[element_id] = (labels, props)

    def add_edge(self, element_id, endpoints, label, props):
        if element_id in self.edges:
            return
        logging.debug(f"collecting edge {element_id}")
        self.edges[element_id] = (label, endpoints, props)

    # ---------- 2. checking ----------
    def dangling_edge(self, edge_id, endpoints):
        """True if the source or target node of the edge was not loaded."""
        dangling = False
        if endpoints[0] not in self.nodes:
            logging.warning(f"edge {edge_id} has no source node {endpoints[0]}, skipped")
            dangling = True
        if endpoints[1] not in self.nodes:
            logging.warning(f"edge {edge_id} has no target node {endpoints[1]}, skipped")
            dangling = True
        return dangling

    # ---------- 3. generating facts ----------
    def node_facts(self, element_id):
        labels, props = self.nodes[element_id]
        facts = f"node({element_id}). "
        for label in labels:
            facts += label_clingo_fact(element_id, label)
        for key, value in props.items():
            facts += prop_clingo_fact(element_id, key, value)
        return facts

    def edge_facts(self, element_id):
        label, endpoints, props = self.edges[element_id]
        facts = f"edge({element_id}). "
        facts += endpoint_clingo_fact(element_id, endpoints)
        facts += label_clingo_fact(element_id, label)
        for key, value in props.items():
            facts += prop_clingo_fact(element_id, key, value)
        return facts

    def to_string(self):
        lines = [self.node_facts(node_id) for node_id in self.nodes]
        for edge_id, (_, endpoints, _) in self.edges.items():
            if not self.dangling_edge(edge_id, endpoints):
                lines.append(self.edge_facts(edge_id))
        return "\n".join(lines) + "\n"

    def save(self, path):
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        with open(path, "w") as f:
            f.write(self.to_string())
