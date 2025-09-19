#!/usr/bin/zsh
for plane in A B C
do
	for time in postProcessing/cuttingPlane/*
	do
		timestep=$(basename $time)
		echo ${time}/Plane${plane}.xy 
		
	done
done
