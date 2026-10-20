#!/bin/bash

#where are we?
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILENAME="surf.noz"
SETUP="in.noz"

#Sand Box
xlo=-0.2 #20cm plenum
xhi=0.5 #50cm chamber length
ylo=-0.25 #50cm chamber height
yhi=0.25
zlo=-0.05
zhi=0.05

#Nozzle Parameter
L=0.010 #10cm length
d=0.0001 #100um throat

#Geometry for  rectangle
xmax=$(echo "scale=8; ($L / 2)" | bc)
xmin=-$xmax
ymin1=$(echo "scale=8; ($d / 2)" | bc)
ymin2=-$ymin1
ymax1=$yhi
ymax2=$ylo

#create surface 
python3 $SPARTA_PYTHON_TOOLS/surf_create.py ${SCRIPT_DIR}/$FILENAME \
 rect $xmin $xmax $ymin1 $ymax1 1 1 \
 rect $xmin $xmax $ymin2 $ymax2 1 1 

#Write dimensions to sparta setup file
sed -i -E "s|^.*#SAND_BOX.*$|create_box          $xlo $xhi $ylo $yhi $zlo $zhi #SAND_BOX|" "${SCRIPT_DIR}/${SETUP}"

echo "Wrote dimensions to surface & setup"

mpirun -np 4 spa_mpi < $SETUP

