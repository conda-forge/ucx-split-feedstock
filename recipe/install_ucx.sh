#!/bin/bash

set -xeuo pipefail

EXTRA_ARGS=" --with-rdmacm=${PREFIX} --with-verbs=${PREFIX}"

if [[ "${cuda_compiler_version:-None}" != "None" ]]; then
  EXTRA_ARGS="${EXTRA_ARGS} --with-cuda=${PREFIX}"
fi

cp -f "${BUILD_PREFIX}/share/gnuconfig/config."{guess,sub} .

./contrib/configure-release \
    --build="${BUILD}" \
    --host="${HOST}" \
    --prefix="${PREFIX}" \
    --with-sysroot \
    --disable-static \
    --enable-openmp \
    --enable-cma \
    --enable-mt \
    --with-gnu-ld \
    ${EXTRA_ARGS} || { cat config.log; exit 1; }


make -j${CPU_COUNT}
make install

if [[ "${cuda_compiler_version:-None}" != "None" ]]; then
  install -m 755 "${RECIPE_DIR}/ucx-cuda-post-link.sh" "${PREFIX}/bin/.ucx-post-link.sh"
fi

mkdir -p "${PREFIX}/etc/conda/activate.d"
cp -v "${RECIPE_DIR}/ucx-activate.sh" "${PREFIX}/etc/conda/activate.d/"
