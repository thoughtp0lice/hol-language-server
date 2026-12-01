"""What the parser finds in a file, beside what OCaml's own parser reads there.

`tests/syntax/ocaml_oracle.ml` prints, through compiler-libs, the items the parser
should find: structure-level `let` names, `struct` modules, opens, includes,
and loads. `read_with_parser` prints the same items from this repository's
parser, so the two compare line by line.

As a command, it compares every `.ml` file under the paths given, and needs
OCaml 5.5 or later on PATH, with compiler-libs (part of an opam switch; a
separate package in some Linux distributions):

    uv run python tests/syntax/ocaml_oracle.py PATH...

With `--hol` it reads HOL Light sources, which OCaml cannot parse without
HOL Light's preprocessor, and reports only crashes, warnings, and times.
"""

from __future__ import annotations

import argparse
import difflib
import logging
import os
import re
import shutil
import subprocess
import sys
import time
import traceback
from dataclasses import dataclass, field

from hol_language_server_core.parser import CustomCommands, DefinitionType, parse_text
from hol_language_server_core.text import TextDoc

ORACLE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ocaml_oracle.ml")
# Files per oracle process: keeps the command line short.
BATCH = 200


@dataclass
class Reading:
    # Lines like `def M.x`, in source order; see tests/syntax/ocaml_oracle.ml.
    items: list[str]
    # OCaml's syntax error, or the parser's warnings.
    errors: list[str] = field(default_factory=list)


# The syntax cases follow the OCaml 5.5 manual; older versions reject some.
MINIMUM_OCAML = (5, 5)


class OcamlUnavailable(Exception):
    pass


def ocaml_command() -> list[str]:
    """The command that runs the oracle, or OcamlUnavailable saying why not."""
    ocaml = shutil.which("ocaml")
    if ocaml is None:
        raise OcamlUnavailable("ocaml is not on PATH")
    version = subprocess.run([ocaml, "-vnum"], check=True, capture_output=True, text=True).stdout.strip()
    match = re.match(r"(\d+)\.(\d+)", version)
    if match is None:
        raise OcamlUnavailable(f"cannot read the OCaml version {version!r}")
    if (int(match[1]), int(match[2])) < MINIMUM_OCAML:
        raise OcamlUnavailable(f"OCaml {version} is older than 5.5, which the syntax cases need")
    return [ocaml, "-I", "+compiler-libs", "ocamlcommon.cma", ORACLE]


def read_with_ocaml(command: list[str], paths: list[str]) -> dict[str, Reading]:
    readings: dict[str, Reading] = {}
    for first in range(0, len(paths), BATCH):
        output = subprocess.run(
            [*command, *paths[first:first + BATCH]],
            check=True, capture_output=True, text=True, encoding="utf-8", errors="replace",
        ).stdout
        current = Reading([])
        for line in output.splitlines():
            if line.startswith("file "):
                current = Reading([])
                readings[line[len("file "):]] = current
            elif line.startswith("error "):
                current.errors.append(line[len("error "):])
            else:
                current.items.append(line)
    return readings


class _Collect(logging.Handler):
    def __init__(self) -> None:
        super().__init__(logging.WARNING)
        self.messages: list[str] = []

    def emit(self, record: logging.LogRecord) -> None:
        self.messages.append(record.getMessage())


def read_with_parser(text: str, path: str, custom: CustomCommands, kinds: bool = False) -> Reading:
    """The parser's items; with kinds, each `def` line ends with its definition kind."""
    handler = _Collect()
    logger = logging.getLogger("hol_language_server_core.parser")
    logger.addHandler(handler)
    try:
        result = parse_text(text, path, custom)
    finally:
        logger.removeHandler(handler)
    doc = TextDoc(path, text)
    found: list[tuple[int, str]] = []
    for definition in result.definitions:
        line = "def " + definition.full_name
        if kinds:
            line += " " + DefinitionType(definition.def_type).name
        found.append((definition.offset, line))
    for module in [result.global_module, *result.modules]:
        if module is not result.global_module:
            found.append((module.start, "module " + module.full_name))
        for decl in module.open_decls:
            found.append((decl.start, "open " + decl.name))
        for decl in module.include_decls:
            found.append((decl.start, "include " + decl.name))
    for dependency in result.dependencies:
        found.append((doc.offset_at(dependency.range.start), "dep " + dependency.name))
    found.sort(key=lambda item: item[0])
    return Reading([line for _, line in found], handler.messages)


def source_files(paths: list[str], suffixes: tuple[str, ...]) -> list[str]:
    files: list[str] = []
    for path in paths:
        if os.path.isfile(path):
            files.append(os.path.abspath(path))
            continue
        for root, dirs, names in os.walk(path):
            dirs.sort()
            files.extend(os.path.abspath(os.path.join(root, name)) for name in sorted(names) if name.endswith(suffixes))
    return files


def main() -> None:
    arguments = argparse.ArgumentParser(description="Compare the parser with OCaml's own parser on .ml files.")
    arguments.add_argument("paths", nargs="+", help="files or directories")
    arguments.add_argument("--hol", action="store_true",
                           help="HOL Light sources (.ml and .hl): no comparison, only crashes, warnings and times")
    arguments.add_argument("--show", type=int, default=20, help="differing files to print in full")
    options = arguments.parse_args()
    files = source_files(options.paths, (".ml", ".hl") if options.hol else (".ml",))
    oracle: dict[str, Reading] = {}
    if not options.hol:
        try:
            command = ocaml_command()
        except OcamlUnavailable as error:
            sys.exit(str(error))
        oracle = read_with_ocaml(command, files)
    rejected: list[str] = []
    crashed: list[str] = []
    differing: list[tuple[str, list[str]]] = []
    warned: list[str] = []
    warnings = 0
    definitions = 0
    timings: list[tuple[float, str]] = []
    for path in files:
        if not options.hol and oracle[path].errors:
            rejected.append(path)
            continue
        with open(path, encoding="utf-8", errors="replace") as handle:
            text = handle.read()
        start = time.perf_counter()
        try:
            got = read_with_parser(text, path, CustomCommands())
        except Exception:
            # A crash is the finding: count it and carry on through the corpus.
            crashed.append(path + "\n" + traceback.format_exc())
            continue
        timings.append((time.perf_counter() - start, path))
        definitions += sum(1 for item in got.items if item.startswith("def "))
        if not options.hol and got.items != oracle[path].items:
            diff = list(difflib.unified_diff(oracle[path].items, got.items, "ocaml", "parser", lineterm="", n=0))
            differing.append((path, diff))
        if got.errors:
            warned.append(path)
            warnings += len(got.errors)
    print(f"files: {len(files)}")
    if not options.hol:
        print(f"rejected by OCaml (not compared): {len(rejected)}")
    print(f"parser crashed: {len(crashed)}")
    print(f"parsed: {len(timings)} in {sum(t for t, _ in timings):.2f}s, definitions: {definitions}")
    if not options.hol:
        print(f"equal to OCaml: {len(timings) - len(differing)}, differing: {len(differing)}")
    print(f"files with parser warnings: {len(warned)} ({warnings} warnings)")
    for seconds, path in sorted(timings, reverse=True)[:5]:
        print(f"slowest: {seconds:.3f}s {path}")
    for report in crashed:
        print("crash:", report)
    for path, diff in differing[:options.show]:
        print("differs:", path)
        for line in diff[2:]:
            print("  " + line)


if __name__ == "__main__":
    main()
