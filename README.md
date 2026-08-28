# wordcount

Word frequency analysis for plain text and markdown, with no dependencies
outside the Python standard library.

`wordcount` reads one or more files, tokenizes them, and reports the words that
appear most often. It understands markdown well enough to ignore fenced code
blocks and inline code spans, so prose statistics are not skewed by variable
names and shell commands.

## Installation

Install from the project directory with `uv`:

```bash
uv pip install .
```

Or run it directly without installing:

```bash
uv run wordcount README.md
```

## Usage

Analyze a single file:

```bash
wordcount README.md
```

Analyze several files at once. Their contents are concatenated before counting,
so the result describes the collection as a whole:

```bash
wordcount docs/*.md
```

Read from standard input when no paths are given:

```bash
cat article.txt | wordcount
```

## Options

| Flag | Description |
|------|-------------|
| `-n`, `--top N` | Show the N most frequent words. Defaults to 20. |
| `-m`, `--markdown` | Strip fenced and inline code before counting. |
| `-s`, `--stopwords` | Exclude common English words such as "the" and "and". |
| `--json` | Emit machine-readable JSON instead of a table. |

## Examples

Find the ten most meaningful words in a markdown document, ignoring both code
and common filler words:

```bash
wordcount --markdown --stopwords --top 10 README.md
```

Produce JSON for further processing:

```bash
wordcount --json --top 5 README.md
```

The JSON output reports the total token count, the number of distinct words,
and the ranked list:

```json
{
  "total": 412,
  "unique": 188,
  "top": [["wordcount", 14], ["words", 9]]
}
```

## How it works

Tokenization is deliberately simple. Text is lowercased and split on a pattern
that keeps letters, digits, and apostrophes, so contractions such as "doesn't"
survive as a single token. Everything else is treated as a separator.

When `--markdown` is set, fenced code blocks are removed first, followed by
inline code spans. This happens before tokenization, so identifiers inside code
never reach the counter.

The stopword list is intentionally short. It covers articles, common
prepositions, and auxiliary verbs, and nothing more. A longer list would make
the tool opinionated about which words matter, which is a decision better left
to whoever is reading the output.

## Limitations

The tokenizer is built for English and other Latin-script languages. Text
without whitespace word boundaries, such as Chinese or Japanese, will not
tokenize meaningfully. Words are counted as literal strings, so "run" and
"running" are distinct entries; there is no stemming or lemmatization.

## License

MIT
