#!/usr/bin/zsh
for plane in A B C
do
	mkdir -p animation/pressures/${plane}
	mkdir -p animation/velocities/${plane}
	for time in postProcessing/cuttingPlane/*
	do
		timestep=$(basename $time)
		
		sed "1d" ${time}/Plane${plane}.xy |
		tr -s ' ' |
		cut -d' ' -f1-4,6 |
		gnuplot -e "set terminal png;\
					set output \"animation/pressures/${plane}/$timestep.png\";\
					set view map;\
					set pm3d map;\
					set pm3d interpolate 2,2;\
					splot '<cat';"
	done
	
	pushd . > /dev/null
	
	cd animation/pressures/${plane}
	
	cat $(find . -type f -name "*.png" | sort --version-sort) |
	ffmpeg -framerate 10 -i - pressures.avi
	
	popd > /dev/null
done
