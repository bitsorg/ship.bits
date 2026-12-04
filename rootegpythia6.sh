package: ROOTEGPythia6
version: "%(tag_basename)s"
tag: v6.28.0-ship1
source: https://github.com/ShipSoft/ROOTEGPythia6
requires:
  - CMake
  - ROOT
  - pythia6
build_requires:
  - bits-recipe-tools
  - "GCC-Toolchain:(?!osx)"
env:
  ROOTEGPYTHIA6: "$ROOTEGPYTHIA6_ROOT"
prepend_path:
  CMAKE_MODULE_PATH: "$ROOTEGPYTHIA6_ROOT/lib/cmake/ROOTEGPythia6/Modules"
prefer_system_check: |
    if [ ! -z "$ROOTEGPYTHIA6_VERSION" ]; then
        exit 0
    fi
    exit 1
---
#!/bin/bash -e
##############################
. $(bits-include CMakeRecipe)
##############################
MODULE_OPTIONS="--bin --lib --root-inc"
##############################
function Configure() {
  # Patch the private source copy (BITS_CMAKE_SRC); SOURCES is read-only. perl,
  # not sed -i, behaves the same on GNU and BSD (macOS).

  # 1) The bundled FindPythia6 hardcodes libPythia6.so; bits installs
  #    lib/libpythia6.<ext> (.dylib on macOS, .so on Linux). Point it at the
  #    correct name and platform suffix.
  # shellcheck disable=SC2016
  perl -i -pe 's{libPythia6\.so}{libpythia6\${CMAKE_SHARED_LIBRARY_SUFFIX}}g;' \
    "$BITS_CMAKE_SRC/cmake/Modules/FindPythia6.cmake"

  # 2) The config's own ROOTEGPythia6_LIB_DIR probe hardcodes libEGPythia6.so;
  #    match the platform suffix so find_package(ROOTEGPythia6) resolves on macOS.
  # shellcheck disable=SC2016
  perl -i -pe 's{libEGPythia6\.so}{libEGPythia6\${CMAKE_SHARED_LIBRARY_SUFFIX}}g' \
    "$BITS_CMAKE_SRC/cmake/Templates/ROOTEGPythia6Config.cmake.in"

  cmake -S "$BITS_CMAKE_SRC" -B "$BITS_CMAKE_BUILD"                    \
    -DCMAKE_INSTALL_PREFIX="$INSTALLROOT"                             \
    -DCMAKE_INSTALL_LIBDIR=lib                                        \
    ${CMAKE_BUILD_TYPE:+-DCMAKE_BUILD_TYPE=$CMAKE_BUILD_TYPE}         \
    ${CMAKE_PREFIX_PATH:+-DCMAKE_PREFIX_PATH="${CMAKE_PREFIX_PATH}"}  \
    -DROOTEGPythia6_Pythia6_BUILTIN=OFF                               \
    -DPYTHIA6_LIB_DIR="$PYTHIA6_ROOT/lib"                             \
    -DCMAKE_POLICY_DEFAULT_CMP0144=NEW
}

function PostInstall() {
  # What env:/prepend_path: give a build, for bits enter too.
  cat >> "$MODULEFILE" <<'EoF'
setenv ROOTEGPYTHIA6 $PKG_ROOT
prepend-path CMAKE_MODULE_PATH $PKG_ROOT/lib/cmake/ROOTEGPythia6/Modules
EoF
}
