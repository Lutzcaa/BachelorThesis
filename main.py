import argparse
import logging
import sys

from converter import GraphConverter
from pg_typing import PGTypeChecker
   
def cmd_convert(args):
    g = GraphConverter()
    g.load_files(*args.input)
    if args.output:
        g.save(args.output)
        print("Saved to file: " + args.output)
    else:
        print("Converted clingo facts")
        print(g.to_string())

def cmd_type(args):
    type_checker = PGTypeChecker(stats=args.stats)
    type_checker.load_files(*args.input)
    type_checker.solve()
    if args.stats:
        logging.info("\n" + type_checker.format_stats())
    if args.output:
        type_checker.save(args.output)
        print("Saved to file: " + args.output)
    else:
        print("Completed typing")
        print(type_checker.format())
def cmd_check(args):
    g = GraphConverter()
    g.load_files(*args.input)
    converted_facts = g.to_string()
    if args.facts:
        g.save(args.facts)
        print("Saved converted clingo facts to file: " + args.facts)
    else:
        print("Converted clingo facts")
        print(g.to_string())
    type_checker = PGTypeChecker(stats=args.stats)
    for f in args.schema:
        type_checker.load_files(f)
    type_checker.add_facts(converted_facts)
    type_checker.solve()
    if args.output:
        type_checker.save(args.output)
        print("Saved to file: " + args.output)
    else:
        print("Completed typing")
        print(type_checker.format())
    if args.stats:
        logging.info("\n" + type_checker.format_stats())

def main():
    logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")

    parser = argparse.ArgumentParser(
        description="Type the nodes and edges of a property graph against PG-Types, using clingo.")
    sub = parser.add_subparsers(dest="command", required=True, metavar="COMMAND")

    # python main.py convert nodes.json edges.json -o graph.lp
    p_convert = sub.add_parser(
        "convert",
        help="convert Neo4j JSON exports into clingo facts",
        description="Convert one or more JSON exports of a Cypher query (Neo4j Browser format) "
                    "into clingo facts. Prints the facts unless -o is given.")
    p_convert.add_argument("input", nargs="+", metavar="JSON",
                           help="JSON export(s) of a Cypher query")
    p_convert.add_argument("-o", "--output", metavar="FILE",
                           help="write the facts to FILE instead of printing them")

    # python main.py type schema.lp graph.lp -o typing.txt
    p_type = sub.add_parser(
        "type",
        help="type a graph given as clingo facts",
        description="Compute the typing of a graph that is already given as clingo facts: "
                    "for every node and edge, the types it conforms to.")
    p_type.add_argument("input", nargs="+", metavar="LP",
                        help="schema and graph files in clingo format (.lp)")
    p_type.add_argument("-o", "--output", metavar="FILE",
                        help="write the typing to FILE instead of printing it")
    p_type.add_argument("--stats", action="store_true",
                        help="print grounding/solving statistics")

    # python main.py check --schema schema.lp nodes.json edges.json --facts graph.lp
    p_check = sub.add_parser(
        "check",
        help="convert JSON exports and type them in one step",
        description="Convert JSON exports of a Cypher query and compute their typing "
                    "against the given schema, without an intermediate file.")
    p_check.add_argument("input", nargs="+", metavar="JSON",
                         help="JSON export(s) of a Cypher query")
    p_check.add_argument("--schema", nargs="+", required=True, metavar="LP",
                         help="schema file(s) in clingo format (.lp)")
    p_check.add_argument("-o", "--output", metavar="FILE",
                         help="write the typing to FILE instead of printing it")
    p_check.add_argument("--facts", metavar="FILE",
                         help="also save the converted facts to FILE")

    p_check.add_argument("--stats", action="store_true",
                        help="print grounding/solving statistics")

    p_convert.set_defaults(func=cmd_convert)
    p_type.set_defaults(func=cmd_type)
    p_check.set_defaults(func=cmd_check)

    args = parser.parse_args()

    args.func(args)

if __name__ == "__main__":
    main()