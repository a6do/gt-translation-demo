"""Tokenization and frequency counting."""

import re
from collections import Counter

WORD_RE = re.compile(r"[a-z0-9']+")

CODE_BLOCK_RE = re.compile(r"```.*?```", re.DOTALL)
INLINE_CODE_RE = re.compile(r"`[^`]*`")

DEFAULT_STOPWORDS = frozenset("""
a an and are as at be by for from has have he in is it its of on or that the
to was were will with you your this these those but not if then than
""".split())


def strip_code(text: str) -> str:
    """Remove fenced and inline code spans from markdown."""
    text = CODE_BLOCK_RE.sub(" ", text)
    return INLINE_CODE_RE.sub(" ", text)


def tokenize(text: str, markdown: bool = False) -> list[str]:
    """Split text into lowercase word tokens."""
    if markdown:
        text = strip_code(text)
    return WORD_RE.findall(text.lower())


def count(tokens: list[str], stopwords: frozenset[str] | None = None) -> Counter:
    """Count token frequencies, optionally excluding stopwords."""
    if stopwords:
        tokens = [t for t in tokens if t not in stopwords]
    return Counter(tokens)
