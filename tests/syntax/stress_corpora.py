"""Stress the parser on large corpora. Not part of the test suite.

Fetches three public corpora at pinned commits into a cache directory and
runs `tests/syntax/ocaml_oracle.py` on each: the OCaml compiler sources and
ocamlformat's tests are compared with OCaml's own parser (needs OCaml 5.5
or later on PATH, see tests/syntax/ocaml_oracle.py), Flyspeck is read as HOL Light
(crashes, warnings and times only). Local HOL Light and s2n-bignum checkouts
are added with `--hol-light` and `--s2n-bignum`.

    uv run python tests/syntax/stress_corpora.py [--only NAME...] [--hol-light DIR] [--s2n-bignum DIR]
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from dataclasses import dataclass

from ocaml_oracle import OcamlUnavailable, ocaml_command

ORACLE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ocaml_oracle.py")


@dataclass(frozen=True)
class Corpus:
    name: str
    url: str
    commit: str
    # Directories inside the checkout to fetch and read.
    paths: tuple[str, ...]
    # Read as HOL Light (`--hol`) instead of comparing with OCaml.
    hol: bool


CORPORA = [
    # Branch 5.5.
    Corpus("ocaml", "https://github.com/ocaml/ocaml", "1e321f8cc6225179400ad57b357723123a0aba49",
           ("testsuite/tests", "stdlib", "parsing", "typing"), False),
    # Release 0.30.0.
    Corpus("ocamlformat", "https://github.com/ocaml-ppx/ocamlformat", "8700adc1dad91f5d38eac7dc857e881c3674db86",
           ("test/passing",), False),
    Corpus("flyspeck", "https://github.com/flyspeck/flyspeck", "32948714cdf06d700af2c993c9a92b7b551d7af5",
           ("text_formalization",), True),
]


def git(*arguments: str) -> str:
    return subprocess.run(["git", *arguments], check=True, capture_output=True, text=True).stdout.strip()


def fetch(corpus: Corpus, cache: str) -> str:
    """The corpus checked out at its commit under `cache`, fetched if missing."""
    checkout = os.path.join(cache, corpus.name)
    if os.path.isdir(os.path.join(checkout, ".git")) and git("-C", checkout, "rev-parse", "HEAD") == corpus.commit:
        return checkout
    shutil.rmtree(checkout, ignore_errors=True)
    print(f"fetching {corpus.name} at {corpus.commit[:7]}", flush=True)
    git("init", "-q", checkout)
    git("-C", checkout, "remote", "add", "origin", corpus.url)
    git("-C", checkout, "sparse-checkout", "set", *corpus.paths)
    git("-C", checkout, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", corpus.commit)
    git("-C", checkout, "checkout", "-q", "FETCH_HEAD")
    return checkout


def run_oracle(name: str, paths: list[str], hol: bool, show: int) -> None:
    print(f"\n== {name}", flush=True)
    command = [sys.executable, ORACLE, *paths, "--show", str(show)]
    if hol:
        command.append("--hol")
    subprocess.run(command, check=True)


def hol_light_paths(checkout: str) -> list[str]:
    # `_opam` holds an opam switch's OCaml sources, not HOL Light.
    return [os.path.join(checkout, name) for name in sorted(os.listdir(checkout)) if name != "_opam"]


def main() -> None:
    names = [corpus.name for corpus in CORPORA]
    arguments = argparse.ArgumentParser(description="Stress the parser on large OCaml and HOL Light corpora.")
    arguments.add_argument("--only", nargs="+", choices=names, default=names,
                           help="downloaded corpora to run (default: all)")
    arguments.add_argument("--hol-light", help="a local HOL Light checkout to read as well")
    arguments.add_argument("--s2n-bignum", help="a local s2n-bignum checkout to read as well")
    arguments.add_argument("--cache", default=os.path.join(
        os.environ.get("XDG_CACHE_HOME", os.path.expanduser("~/.cache")), "hol-language-server", "stress"),
        help="where the downloaded corpora are kept (default: %(default)s)")
    arguments.add_argument("--show", type=int, default=0, help="differing files to print in full, per corpus")
    options = arguments.parse_args()
    selected = [corpus for corpus in CORPORA if corpus.name in options.only]
    if any(not corpus.hol for corpus in selected):
        try:
            ocaml_command()
        except OcamlUnavailable as error:
            sys.exit(f"{error}; install OCaml 5.5 or later, or pass --only flyspeck")
    for corpus in selected:
        checkout = fetch(corpus, options.cache)
        run_oracle(corpus.name, [os.path.join(checkout, path) for path in corpus.paths], corpus.hol, options.show)
    if options.hol_light is not None:
        run_oracle("hol-light", hol_light_paths(options.hol_light), True, options.show)
    if options.s2n_bignum is not None:
        run_oracle("s2n-bignum", [options.s2n_bignum], True, options.show)


if __name__ == "__main__":
    main()
