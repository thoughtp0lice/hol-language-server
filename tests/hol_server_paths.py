"""Fixture checkouts for the hol-language-server tests."""

import os

# definitions.hl and modules.hl are vscode-hol-light's src/test/examples
# files at commit 4840100, byte for byte.
EXAMPLES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "examples")
HOL = os.path.join(EXAMPLES, "hol")
PROJECT = os.path.join(EXAMPLES, "project")
