#!/bin/bash
# Exercise an installed wheel against the dependencies a user resolves from PyPI.
set -euo pipefail
if [[ $# != 2 || $1 != *.whl || ! -f $1 ]]; then
  echo "Usage: bash tests/check-wheel.sh WHEEL PYTHON_VERSION" >&2
  exit 2
fi
wheel="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
tests="$(cd "$(dirname "$0")" && pwd)"
export QT_QPA_PLATFORM=offscreen
unset PYTHONPATH
uv run --no-config --no-project --isolated --python "$2" \
  --default-index https://pypi.org/simple --refresh-package vtracer \
  --with "$wheel" --with pytest -- python -I -m pytest -q \
  "$tests/test_cli_gui.py::test_coaster_command" \
  "$tests/test_pipeline.py::test_design_has_one_path_per_color_and_no_base" \
  "$tests/test_pipeline.py::test_letter_counters_stay_holes" \
  "$tests/test_pipeline.py::test_translates_are_baked_into_absolute_coordinates"
