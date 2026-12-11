"""Placeholder test so CI has something to run until the first feature lands."""

import re

import dockchain


def test_version_is_semver():
    assert re.fullmatch(r"\d+\.\d+\.\d+", dockchain.__version__)
