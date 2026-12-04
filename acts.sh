package: acts
description: ACTS track reconstruction, SHiP's fork with the Python bindings FairShip imports
# shipdist's build: webbjm/acts at this commit (version 999.999.999 upstream main, July 2026).
version: "ship-946fd01"
tag: "946fd01b881b01c37cfd40a6880517ea8356ab6a"
source: https://github.com/webbjm/acts.git
requires:
  - CMake
  - ROOT
  - pythia8
  - hepmc3
  - Boost
  - eigen
  - tbb
  - Python
build_requires:
  - bits-recipe-tools
  - pybind11
  - jsonmcpp
  - uv
  - "GCC-Toolchain:(?!osx)"
license: MPL-2.0
system:
  sandbox_network: "off"   # network allowed: its codegen `uv run` fetches Python 3.13 and numpy/sympy/particle
prepend_path:
  PYTHONPATH: "$ACTS_ROOT/python"
  ROOT_INCLUDE_PATH: "$ACTS_ROOT/include"
---
#!/bin/bash -e
##############################
. $(bits-include CMakeRecipe)
##############################
MODULE_OPTIONS="--bin --lib --root-inc"
##############################
# Options as shipdist's acts.sh, with pybind11 and nlohmann_json from the stack
# rather than fetched, and uv from the stack (its codegen would download uv).
function Configure() {
  # pybind11 is a pip package: its CMake config is in its site-packages tree.
  _pyver=$(python3 -c 'import sys; print("python%d.%d" % sys.version_info[:2])')
  export pybind11_DIR="${PYBIND11_ROOT}/lib/${_pyver}/site-packages/pybind11/share/cmake/pybind11"
  cmake -S "$BITS_CMAKE_SRC" -B "$BITS_CMAKE_BUILD" \
      -DCMAKE_INSTALL_PREFIX="${INSTALLROOT}" \
    ${CMAKE_PREFIX_PATH:+-DCMAKE_PREFIX_PATH="${CMAKE_PREFIX_PATH}"} \
      -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_CXX_STANDARD="${CXXSTD:-20}" \
    -DACTS_BUILD_FATRAS=ON \
    -DACTS_BUILD_PLUGIN_TGEO=ON \
    -DACTS_BUILD_ANALYSIS_APPS=ON \
    -DACTS_BUILD_EXAMPLES=ON \
    -DACTS_BUILD_EXAMPLES_PYTHON_BINDINGS=ON \
    -DACTS_BUILD_EXAMPLES_PYTHIA8=ON \
    -DACTS_BUILD_UNITTESTS=OFF \
    -DACTS_USE_SYSTEM_PYBIND11=ON \
    -DACTS_USE_SYSTEM_NLOHMANN_JSON=ON \
    -DCMAKE_POLICY_DEFAULT_CMP0144=NEW
}
function PostInstall() {
  # What prepend_path: gives a build, for bits enter too.
  cat >> "$MODULEFILE" <<'EoF'
prepend-path PYTHONPATH $PKG_ROOT/python
EoF
}
