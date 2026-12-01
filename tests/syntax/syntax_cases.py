"""Reads the cases of `tests/syntax/cases/*.ml`.

A case starts at a header comment at the start of a line and runs to the next
one:

    (*@ CATEGORY [CATEGORY...] [+hol] [+crlf]
    known: why the parser does not find this yet
    ITEM
    ...
    *)
    SOURCE

- CATEGORY: what the case covers, as listed in `tests/syntax/cases/categories.txt`.
  The first one names the case.
- `+hol`: HOL Light, not OCaml: OCaml's parser is not asked, and each `def`
  item carries the definition kind.
- `+crlf`: the source is read with CRLF line ends.
- `known:`: the parser is expected to fail this case, for the reason given.
- ITEM: the lines `tests/syntax/ocaml_oracle.ml` prints for SOURCE, in order.
"""

from __future__ import annotations

import os
import re
from dataclasses import dataclass

SYNTAX = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cases")

_HEADER = re.compile(r"^\(\*@ (?P<header>.*?)\n(?P<body>.*?)^\*\)\n", re.M | re.S)


@dataclass
class Case:
    name: str
    categories: list[str]
    file: str
    line: int
    hol: bool
    known: str | None
    items: list[str]
    source: str


def read_cases() -> list[Case]:
    cases: list[Case] = []
    for file in sorted(os.listdir(SYNTAX)):
        if not file.endswith(".ml"):
            continue
        with open(os.path.join(SYNTAX, file), encoding="utf-8") as handle:
            text = handle.read()
        headers = list(_HEADER.finditer(text))
        if not headers or text[:headers[0].start()].strip():
            raise ValueError(f"{file}: text before the first case header")
        for index, header in enumerate(headers):
            end = headers[index + 1].start() if index + 1 < len(headers) else len(text)
            words = header.group("header").split()
            categories = [word for word in words if not word.startswith("+")]
            flags = {word for word in words if word.startswith("+")}
            unknown = flags - {"+hol", "+crlf"}
            if unknown:
                raise ValueError(f"{file}: unknown flags {sorted(unknown)}")
            known: str | None = None
            items: list[str] = []
            for line in header.group("body").splitlines():
                if line.startswith("known: "):
                    known = line[len("known: "):]
                elif line:
                    items.append(line)
            source = text[header.end():end].rstrip("\n") + "\n"
            if "+crlf" in flags:
                source = source.replace("\n", "\r\n")
            cases.append(Case(
                categories[0], categories, file, text.count("\n", 0, header.start()) + 1,
                "+hol" in flags, known, items, source,
            ))
    return cases


def read_categories() -> list[str]:
    """Category names in `categories.txt`, from its lines `- NAME: production`."""
    with open(os.path.join(SYNTAX, "categories.txt"), encoding="utf-8") as handle:
        return [line[2:].split(":", 1)[0] for line in handle if line.startswith("- ")]
