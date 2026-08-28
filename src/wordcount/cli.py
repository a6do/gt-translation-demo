"""Command line interface for wordcount."""

import argparse
import json
import sys
from pathlib import Path

from wordcount.counter import DEFAULT_STOPWORDS, count, tokenize


def build_parser() -> argparse.ArgumentParser:
    """Construct the argument parser."""
    parser = argparse.ArgumentParser(
        prog="wordcount",
        description="Count word frequencies in text and markdown files.",
    )
    parser.add_argument("paths", nargs="*", type=Path, help="files to analyze (default: stdin)")
    parser.add_argument("-n", "--top", type=int, default=20, help="how many words to show")
    parser.add_argument("-m", "--markdown", action="store_true", help="strip code blocks first")
    parser.add_argument("-s", "--stopwords", action="store_true", help="exclude common words")
    parser.add_argument("--json", action="store_true", dest="as_json", help="emit JSON")
    return parser


def read_sources(paths: list[Path]) -> str:
    """Read all input files, or stdin when no paths are given."""
    if not paths:
        return sys.stdin.read()
    return "\n".join(p.read_text(encoding="utf-8") for p in paths)


def main() -> int:
    """Entry point."""
    args = build_parser().parse_args()
    text = read_sources(args.paths)

    tokens = tokenize(text, markdown=args.markdown)
    stopwords = DEFAULT_STOPWORDS if args.stopwords else None
    counts = count(tokens, stopwords)
    top = counts.most_common(args.top)

    if args.as_json:
        print(json.dumps({"total": len(tokens), "unique": len(counts), "top": top}, indent=2))
    else:
        width = max((len(w) for w, _ in top), default=0)
        for word, n in top:
            print(f"{word:<{width}}  {n}")
        print(f"\n{len(tokens)} tokens, {len(counts)} unique")

    return 0


if __name__ == "__main__":
    sys.exit(main())
