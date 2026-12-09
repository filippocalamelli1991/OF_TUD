#!/usr/bin/bash

# run after mesh generation

NPROC=8
LOG="log.simpleFoam"

if [ ! -d "constant/polyMesh" ]; then
	echo "run blockMesh first!"
	exit 1
else
	echo "Starting: simpleFoam"
	SECONDS=0
        mpirun -np "$NPROC" simpleFoam -parallel>$LOG 2>&1 # reindirizzo stdout di simpleFoam nel log 
	echo "Completed: simpleFoam in $SECONDS >> $LOG
	echo "Completed: simpleFoam in $SECONDS
fi
