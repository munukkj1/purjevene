import numpy as np

def k(I,U):
	#Turbulentti kineettinen energia intensiteetin (I) ja karakteristisen nopeuden (U) funktiona
	return 1.5*(I*U)**2
	
def omega(k,L):
	#Spesifi dissipaatio turbulentin kineettisen energian (k) ja karakteristisen pituuden (L) funktiona
	C_mu = 0.09	#empiirinen vakio
	return (np.sqrt(k)/(L*np.sqrt(np.sqrt(C_mu))))
	
I = float(input("Turbulenssin intensiteetti [0 < I << 1] = "))
U = float(input("Karakteristinen vauhti [m/s] = "))
L = float(input("Karakteristinen pituus [m] = "))

print("\nI = {:.3f} %,\nU = {:.3f} m/s,\nL = {:.3f} m".format(100*I, U, L))
print("\nk = {:.3E},\nomega = {:.3E}".format(k(I,U), omega(k(I,U),L)))
