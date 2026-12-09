
#!/usr/bin/env bash

set -euo pipefail

# Delft - Parallel mesh generation
# OpenFOAM v2412

NPROC=8

# Always work in the directory containing this script
cd "$(dirname "$0")"

echo "=================================="
echo " Delft mesh generation"
echo " MPI processes: $NPROC"
echo "=================================="

# Check OpenFOAM environment
if ! command -v blockMesh >/dev/null 2>&1; then
    echo "ERROR: OpenFOAM is not active."
    echo "Run 'openfoam2412' first."
    exit 1
fi

run_step()
{
    local name="$1"
    shift

    echo ""
    echo ">>> Starting: $name"
    SECONDS=0

    if "$@" > "log.$name" 2>&1; then
        echo "<<< Completed: $name (${SECONDS} s)"
    else
        echo "ERROR in $name"
        tail -n 40 "log.$name"
        exit 1
    fi
}

run_step blockMesh \
    blockMesh

run_step surfaceFeatureExtract \
    surfaceFeatureExtract

run_step decomposePar \
    decomposePar -force

run_step snappyHexMesh \
    mpirun -np "$NPROC" snappyHexMesh -parallel -overwrite

run_step reconstructParMesh \
    reconstructParMesh -constant

rm -r proc*

run_step checkMesh \
    checkMesh -allGeometry -allTopology

echo ""
echo "=================================="
echo " Mesh workflow completed"
echo "=================================="
echo "Check log.checkMesh for mesh quality."
