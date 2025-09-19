#!/usr/bin/python3
import os
import numpy as np
from matplotlib import pyplot as plt

planes = ["A", "B", "C"]
pp_path = "postProcessing/cuttingPlane/"
anim_path = "animation"
times = os.listdir(pp_path)
for plane in planes:
	for time in times:
		pressure_path = "{}/{}/Plane{}".format(anim_path, "pressure", plane)
		velocity_path = "{}/{}/Plane{}".format(anim_path, "velocity", plane)
		datafile = "{}/{}/Plane{}.xy".format(pp_path, time, plane)
		
		os.makedirs(pressure_path, exist_ok = True)
		os.makedirs(velocity_path, exist_ok = True)
		
		data = np.loadtxt(datafile)
		x = data[:,0]
		y = data[:,1]
		p = data[:,3]
		U = data[:,4:6]
		U_mag = (U*U).sum(axis=1)

		plt.figure()
		plt.tricontourf(x,y,p)
		plt.savefig("{}/{}.png".format(pressure_path,time), dpi=256)
		plt.close()

		plt.figure()


		plt.tricontourf(x,y,U_mag)
		plt.savefig("{}/{}.png".format(velocity_path,time), dpi=256)
		plt.close()

