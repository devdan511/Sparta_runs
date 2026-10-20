#!/bin/bash

#where are we?
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILENAME="noz.surf"
SETUP="in.free"

#Sand Box
xlo=-0.025 
xhi=0.025 #50cm chamber length
ylo=0.0 #axisymmetric
yhi=0.025
zlo=-0.00005
zhi=0.00005

#Nozzle Parameter
L=0.01 #10cm length
d=0.001 #1mm throat
plen=0.000 #gas plenum

#Geometry for  rectangle
xmin=$(echo "scale=8; ($xlo + $plen)" | bc)
xmax=$(echo "scale=8; ($xmin + $L)" | bc)
ymin1=$(echo "scale=8; ($d / 2)" | bc)
ymin2=$ylo
ymax1=$yhi
ymax2=-$ymin1

#create surface 
python3 $SPARTA_PYTHON_TOOLS/../surf_create.py ${SCRIPT_DIR}/$FILENAME \
 rect $xmin $ymin1 $xmax $ymax1 1 1 \
 #rect $xmin $ymin2 $xmax $ymax2 1 1 

#Write dimensions to sparta setup file
sed -i -E "s|^.*#SAND_BOX.*$|create_box          $xlo $xhi $ylo $yhi $zlo $zhi #SAND_BOX|" "${SCRIPT_DIR}/${SETUP}"
sed -i -E "s|^.*#INLET.*$|region              tube block INF INF 0.0 $ymin1 INF INF #INLET|" "${SCRIPT_DIR}/${SETUP}"

echo "Wrote dimensions to surface & setup"

#mpirun -np 4 spa_mpi < $SETUP

