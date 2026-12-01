"""The parser against the syntax of the OCaml 5.5 manual (the cases in
tests/syntax/cases/) and against the parser tests of vscode-hol-light."""

import os
from pathlib import Path

import pytest
from hol_server_paths import EXAMPLES
from ocaml_oracle import OcamlUnavailable, Reading, ocaml_command, read_with_ocaml, read_with_parser
from syntax_cases import Case, read_cases, read_categories

from hol_language_server_core.parser import CustomCommands, DefinitionType, parse_text
from hol_language_server_core.text import Position, TextDoc

CASES = read_cases()


def case_param(case: Case) -> object:
    marks = [] if case.known is None else [pytest.mark.xfail(strict=True, reason=case.known)]
    return pytest.param(case, id=case.name, marks=marks)


@pytest.mark.parametrize("case", [case_param(case) for case in CASES])
def test_parser_reads_case(case: Case):
    reading = read_with_parser(case.source, case.file, CustomCommands(), kinds=case.hol)
    assert (reading.items, reading.errors) == (case.items, [])


@pytest.fixture(scope="module")
def ocaml_readings(tmp_path_factory: pytest.TempPathFactory) -> dict[str, Reading]:
    try:
        command = ocaml_command()
    except OcamlUnavailable as error:
        pytest.skip(str(error))
    directory = tmp_path_factory.mktemp("cases")
    paths: list[str] = []
    for case in CASES:
        if not case.hol:
            path = directory / f"{case.name}.ml"
            path.write_text(case.source, encoding="utf-8", newline="")
            paths.append(str(path))
    return {Path(path).stem: reading for path, reading in read_with_ocaml(command, paths).items()}


@pytest.mark.parametrize("case", [pytest.param(case, id=case.name) for case in CASES if not case.hol])
def test_expected_items_are_what_ocaml_reads(case: Case, ocaml_readings: dict[str, Reading]):
    reading = ocaml_readings[case.name]
    assert (reading.items, reading.errors) == (case.items, [])


def test_every_category_has_a_case():
    categories = read_categories()
    assert len(categories) == len(set(categories))
    names = [case.name for case in CASES]
    assert len(names) == len(set(names))
    covered = {category for case in CASES for category in case.categories}
    assert sorted(set(categories) - covered) == []
    assert sorted(covered - set(categories)) == []


def test_cases_are_read_from_every_file():
    files = sorted(name for name in os.listdir(os.path.join(os.path.dirname(__file__), "cases")) if name.endswith(".ml"))
    assert sorted({case.file for case in CASES}) == files


# The tests of src/test/suite/parser.test.ts, ported from vscode-hol-light
# (https://github.com/hol-light-family/vscode-hol-light, commit 4840100,
# MIT License, Copyright (c) 2018 Alexey Solovyev). Each test names the file
# and lines it ports.


def read_example(name: str) -> TextDoc:
    path = os.path.join(EXAMPLES, name)
    with open(path, encoding="utf-8") as handle:
        return TextDoc(path, handle.read())


# src/test/suite/parser.test.ts:16-30
def test_parser_definitions_hl():
    doc = read_example("definitions.hl")
    result = parse_text(doc.text, doc.path, CustomCommands())
    assert len(result.definitions) == 36
    assert len(result.dependencies) == 1
    assert len(result.modules) == 0
    assert result.global_module.open_decls == []
    assert len([d for d in result.definitions if d.def_type == DefinitionType.theorem]) == 1


# src/test/suite/parser.test.ts:32-58
def test_parser_modules_hl():
    doc = read_example("modules.hl")
    result = parse_text(doc.text, doc.path, CustomCommands())
    # vscode-hol-light expects 5: it misses newMap1 and exists1, which
    # follow a `type` item not ended by `;;`.
    assert len(result.definitions) == 7
    assert len(result.dependencies) == 0
    assert len(result.modules) == 6
    [open_decl] = result.global_module.open_decls
    assert open_decl.name == "Utils"
    assert (doc.position_at(open_decl.start), doc.position_at(open_decl.end)) == (
        Position(42, 0),
        Position(42, 10),
    )
    mods = result.modules
    assert [m.full_name for m in mods] == [
        "Utils", "Utils.Pair", "Utils.List", "Utils.Substlist", "Mmap", "Mmap.Make",
    ]
    assert mods[0].modules == [mods[1], mods[2], mods[3]]
    assert all(mods[i + 1].start > mods[i].start for i in range(len(mods) - 1))
