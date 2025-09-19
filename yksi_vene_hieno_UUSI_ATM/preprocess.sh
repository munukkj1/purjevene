#!/usr/bin/zsh
RSYNC_FLAGS=(-ruvptLK --mkpath)
set -x
#set -e

function make_boat
{
	MODULES=(hull jib mainsail)

	if [ -f boat.stl ]; then
		rm -rf boat.stl
	fi

	for m in $MODULES
	do
		sed "s/^solid.*$/solid ${m}/g;s/^endsolid.*$/endsolid ${m}/g" ${m}.stl >> boat.stl
	done
}

#clean
rm -rf  constant/polyMesh  || true
rm -rf		constant/geometry/*.eMesh  || true
rm -rf		constant/geometry/boat.stl  || true
rm -rf		constant/geometry/boats.stl  || true
rm -rf		constant/extendedFeatureEdgeMesh || true

pushd . > /dev/null
cd constant/geometry

if [ ! -f boat.stl ]; then
	#make_boat
	MODULES=(hull jib mainsail)

	if [ -f boat.stl ]; then
		rm -rf boat.stl
	fi

	for m in $MODULES
	do
		sed "s/^solid.*$/solid ${m}/g;s/^endsolid.*$/endsolid ${m}/g" ${m}.stl >> boat.stl
	done
fi

boat_angle=20

# Boat initially centered
#Jätin ton ykkös veneen tohon samaan paikkaan (2 1 0) ihan varmuuden varalta, jos olisikin niin, että reunaehdoilla on jokin pieni vaikutus. Eli nyt kun vene 1 on tässä ja leebow-simussa samassa paikassa niin ne ovat varmuudella vertailukelpoisia.
surfaceTransformPoints "translate=(2  1 0)" boat.stl boat1.stl   #(0 5 0) aiemmin
#surfaceTransformPoints "translate=(-2 -1 0)" boat.stl boat2.stl	 #(10 0 0) aiemmin
sed "s/hull/hull1/g;s/mainsail/mainsail1/g;s/jib/jib1/g" boat1.stl >> boats.stl
#sed "s/hull/hull2/g;s/mainsail/mainsail2/g;s/jib/jib2/g" boat2.stl >> boats.stl
#Tuleva nopeus on puhtaasti x-suuntaista, käännetään veneitä
surfaceTransformPoints "Rz=-${boat_angle}" boats.stl boats.stl         #Tilanne jossa tuuli ja vene 4 m/s, 40 asteen kulmassa
#Tällöin x-suunnassa tulevan tuulen nopeus on oltava 7,518 m/s
#Huom. nopeusprofiili ei ole tasainen, josta seuraa, että "apparent" kulma on 20 astetta vain sillä korkeudella, jolla tulevan virtauksen nopeus on tuo 7,518 m/s. Muilla korkeuksilla kulma luonnollisesti enemmän tai vähemmän.

surfaceTransformPoints "translate=(0 0 -0.7)" boats.stl boats.stl


rm -rf boat1.stl
popd > /dev/null

#surfaceFeatures
blockMesh
#snappyHexMesh -overwrite # now in constant / polyMesh
snappyHexMesh
checkMesh


#	1. aja "postProcess -func writeCellCentres"     (huom. CentREs, ei centERs)
#		=> aikakansioissa on nyt Cx, Cy ja Cz tiedostot

#	2. Kopioi (tässä tapauksessa Cy ja Cz) kansioista oikeat inlet koordinaatit yllä mainittuihin "inletX.txt" ja "inletZ.txt" kansioihin. 

#	3. Aja tämä tiedosto (määrittele ensin: vene_vauhti, theta (eli veneen kulma), z_ref (korkeus jolla vene on mainitussa kulmassa tuuleen nähden) ja tuuli_vauhti)
#		=> saat "inletU.txt", "inletOmega.txt" ja "inletk.txt"

#	4. Mene 0-kansioon ja aseta inletille ehdoksi

#postProcess -func writeCellCentres
#for comp in X Y Z
#do
#	sed -n -e '0,/(/d' -e '/)/q;p' 0/C${comp} > inlet${comp}.txt
#done
#
#python3 compute_inlet_profile.py



#decomposePar -force

touch -c -t 01010000 foam.foam
