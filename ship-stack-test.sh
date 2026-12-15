package: ship-stack-test
version: "1"
description: SHiP's stack test - FairShip's simulation, reconstruction and analysis of a few events (bits build --run-tests)
requires:
  - FairShip
build_requires:
  - bits-recipe-tools
  - "GCC-Toolchain:(?!osx)"   # the stack's libstdc++, also when the packages it tests are reused
  - CMake
license: LGPL-3.0-or-later
---
#!/bin/bash -e
##############################
. $(bits-include BitsRecipe)
##############################
MODULE_OPTIONS="--none"
##############################
function Prepare() { true; }   # no sources: the stack it tests is its requirements

# Under bits build --run-tests only: FairShip's particle gun (no input file, offline),
# then its reconstruction and analysis, each a ctest test in order. Its hash changes
# with any package of the stack, so it is tested again whenever one does.
function UnitTest() {
  [ -n "${BITS_RUN_TESTS:-}" ] || return 0
  # FairRoot's, FairLogger's and ROOTEGPythia6's headers reach ROOT_INCLUDE_PATH only in
  # their modulefiles (--root-inc), not in the build environment the test runs in.
  local d; for d in "${FAIRROOT_ROOT:-}" "${FAIRLOGGER_ROOT:-}" "${ROOTEGPYTHIA6_ROOT:-}"; do
    if [ -n "$d" ]; then export ROOT_INCLUDE_PATH="$d/include${ROOT_INCLUDE_PATH:+:$ROOT_INCLUDE_PATH}"; fi
  done
  mkdir -p stack && cat > stack/CMakeLists.txt << 'STACK' &&
cmake_minimum_required(VERSION 3.16)
project(ShipStackTest NONE)
enable_testing()
set(M $ENV{FAIRSHIP}/macro)
add_test(NAME simulation COMMAND python ${M}/run_simScript.py -n 5 --tag stack PG)
add_test(NAME reconstruction COMMAND python ${M}/ShipReco.py -f sim_stack.root -g geo_stack.root)
add_test(NAME analysis COMMAND python ${M}/ShipAna.py -f sim_stack.root -r sim_stack_rec.root -g geo_stack.root)
set_tests_properties(simulation PROPERTIES FIXTURES_SETUP sim)   # a failure: what follows is not run
set_tests_properties(reconstruction PROPERTIES FIXTURES_REQUIRED sim FIXTURES_SETUP rec)
set_tests_properties(analysis PROPERTIES FIXTURES_REQUIRED rec)
STACK
  cmake -S stack -B stack/build &&
  ctest --test-dir stack/build --output-on-failure --no-tests=error --timeout "${BITS_TEST_TIMEOUT:-1500}" \
    ${BITS_TEST_RESULTS:+--output-junit "$BITS_TEST_RESULTS/junit.xml"}
}
