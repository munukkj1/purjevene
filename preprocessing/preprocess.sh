#!/usr/bin/zsh
RSYNC_FLAGS=(-ruvLK --mkpath)
set -x
#set -e

# Missä kulmassa molemmat veneet ovat tuuleen nähden?
BOAT_ANGLE=20
# Missä paikassa veneet ovat suhteessa toisiinsa?

# Sorry vektori manipulointi on vähän hankalaa bashissa, joten tää on käsin.
# zsh tyyppinen sanakirja. __ korvaa välilyönnin, koska välilyöntiä tarvitaan
# normaalin taulukon muodostamiseen myöhemmin. Ekana ekan veneen siirtymä ja 
# jälkimmäsenä toisen. Sanakirjan avain on casen nimi. Myöskään sulkeet ei
# voi olla tässä.

#		"leebow1" "2__-1.69__0 -2__1.69__0"
#		"leebow2" "2.5__-1.69__0 -2.5__1.69__0"
declare -A SETUPS=(
		"leebow3" "3__-1.69__0 -3__1.69__0"	#keskimmäinen. väliä 1,3 m pituussuunnassa (tuli kivasti 0,5 m välein ni muutin 20 cm :D)
		"leebow4" "3.5__-1.69__0 -3.5__1.69__0"
		"leebow5" "4__-1.69__0 -4__1.69__0"
		"tuulen_alla1" "0__1.69__0 0__-1.69__0"	#aluksi rinnakkain
		"tuulen_alla2" "0.5__1.69__0  -0.5__-1.69__0"
		"tuulen_alla3" "1__1.69__0  -1__-1.69__0"
		"tuulen_alla4" "1.5__1.69__0 -1.5__-1.69__0"
		"tuulen_alla5" "2__1.69__0  -2__-1.69__0"
		"tuulen_alla6" "2.5__1.69__0  -2.5__-1.69__0"
		)

function help
{
	echo "RTFM"
}


function make_boat_geometry
{
# Yhden veneen geometria. Ajetaan geometry kansiosta.
# Alla oleva koodi kokoaa veneen kolmesta moduulista ja lopputuloksena on
# boat.stl, joka sisältää yhden veneen.
	echo "${funcstack[0]}: Making boat geometry in $(pwd)"
	if [ ! -f boat.stl ]; then
		MODULES=(hull jib mainsail)

		rm -rf boat.stl

		for m in $MODULES
		do
			sed "s/^solid.*$/solid ${m}/g;s/^endsolid.*$/endsolid ${m}/g" ${m}.stl >> boat.stl
		done
	fi
}

function clean_meshes
{
	rm -rf meshing
}

function clean_cases
{
	for CASE_DIR in "${(@k)SETUPS}"
	do
		for SIMTYPE in RAS DES
		do
			rm -rf ${CASE_DIR}.${SIMTYPE}
		done
	done
}

function make_meshes
{
	for CASE_DIR in "${(@k)SETUPS}"
	do
		BOGUS_DIR=meshing/$CASE_DIR
		if [ -d $BOGUS_DIR/constant/polyMesh ]; then
			echo "${funcstack[0]}: Mesh for $CASE_DIR exists."
			continue # Jos verkko on olemassa niin ei tehdä mitään.
		fi
		echo "${funcstack[0]}: Mesh for $CASE_DIR does not exist so making one."
		rsync $RSYNC_FLAGS[@] base/constant/geometry/*.stl $BOGUS_DIR/constant/geometry 
		rsync $RSYNC_FLAGS[@] base/system/{blockMesh,snappyHexMesh,control}Dict $BOGUS_DIR/system
		# Poistetaan includet controldictistä nopeuden ja turhuuden vuoksi.
		# Eli kaikkia libs rivin jälkeen
		# FIXME tässä mahdollisesti sama virhe kuin alempana oli, mutta se ei tässä tapauksessa haitannut.
		sed -i '/libs/q' $BOGUS_DIR/system/controlDict 
	
		# If anything below puzzles you see
		# https://zsh.sourceforge.io/Doc/Release/Expansion.html
		declare -a TRANSLATIONS=(${=SETUPS[$CASE_DIR]})
		FIRST_TRANSLATION=${TRANSLATIONS[1]//__/ }
		SECOND_TRANSLATION=${TRANSLATIONS[2]//__/ }
		
		echo "${funcstack[0]}: case: $CASE_DIR, 1st boat: $FIRST_TRANSLATION, 2nd boat: $SECOND_TRANSLATION"
		
		pushd . > /dev/null
		cd $BOGUS_DIR
		
		pushd . > /dev/null
		cd constant/geometry
	
		make_boat_geometry
		
		boat_setup $FIRST_TRANSLATION $SECOND_TRANSLATION $BOAT_ANGLE
		
		popd > /dev/null
		
		# && = ja, & = ole hiljaa
		#surfaceFeatures
		{ blockMesh &> log_blockMesh.txt &&\
		snappyHexMesh -overwrite &> log_snappyHexMesh.txt &&\
		checkMesh &> log_checkMesh.txt } &

		popd > /dev/null

	done

	echo "${funcstack[0]}: Waiting for meshing to finish..."

	wait
	
	echo "${funcstack[0]}: Done"
	echo "${funcstack[0]}: Cleaning unnecessary files..."
	for CASE_DIR in "${(@k)SETUPS}"
	do
		BOGUS_DIR=meshing/$CASE_DIR
		rm -rf $BOGUS_DIR/system
		#rm -rf $BOGUS_DIR/log_*
		#rm -rf $BOGUS_DIR/constant/geometry
		# Move one layer up so meshing/leebow1/polyMesh available
		mv $BOGUS_DIR/constant/polyMesh $BOGUS_DIR 
		rm -rf $BOGUS_DIR/constant
	done
	echo "${funcstack[0]}: Done"
}


function make_cases
{
	for CASE in "${(@k)SETUPS}"
	do
		for SIMTYPE in RAS DES
		do
			CASE_DIR=${CASE}.${SIMTYPE}
			rsync $RSYNC_FLAGS[@] base/* $CASE_DIR  --exclude "misc" \
													--exclude "apu" \
													--exclude "vanhat_ja_muut" \
													--exclude "geometry" # Tämä pois sen takia, että verkot on jo muualla
			
			cd $CASE_DIR/constant
			# Vältetään verkon kopioimista. Verkko ei muutu, mutta osa
			# alemmista ja ylemmistä jutuista voi muuttua ja niiden kopioiminen
			# ei ole niin kallista.
			ln -s ../../meshing/$CASE/polyMesh .
			cd ..
			cd ..
			
			# Tehdään sama kuin mitä fileupdate voisi tehdä, mutta tässä koska sitä ei
			# tarvitse muuttaa ajon aikana.

			cp	$CASE_DIR/constant/momentumTransport.$SIMTYPE \
				$CASE_DIR/constant/momentumTransport
			
			cp	$CASE_DIR/system/fvSolution.$SIMTYPE \
				$CASE_DIR/system/fvSolution
			
			cp	$CASE_DIR/system/controlDict.$SIMTYPE \
				$CASE_DIR/system/controlDict
			
			cp	$CASE_DIR/system/fv.$SIMTYPE/* $CASE_DIR/system/

			touch -c -t 01010000 $CASE_DIR/foam.foam
		done
	done
}

function compute_inlet_profile
{
#	1. aja "postProcess -func writeCellCentres"     (huom. CentREs, ei centERs)
#	=> aikakansioissa on nyt Cx, Cy ja Cz tiedostot

#	2. Kopioi (tässä tapauksessa Cy ja Cz) kansioista oikeat inlet koordinaatit
#	yllä mainittuihin "inletX.txt" ja "inletZ.txt" kansioihin. 

#	3. Aja tämä tiedosto (määrittele ensin: vene_vauhti, theta (eli veneen
#	kulma), z_ref (korkeus jolla vene on mainitussa kulmassa tuuleen nähden) ja
#	tuuli_vauhti) => saat "inletU.txt", "inletOmega.txt" ja "inletk.txt"

#	4. Mene 0-kansioon ja aseta inletille ehdoksi

	postProcess -func writeCellCentres

	sed -n "/inlet/,/}/p" 0/Cy | sed -n "/(/,/)/{//\!p}" > inletY.txt
	sed -n "/inlet/,/}/p" 0/Cz | sed -n "/(/,/)/{//\!p}" > inletZ.txt

	python3 base/apu/compute_inlet_profile.py

}
function boat_setup
{
# Alla oleva koodi kopioi yhden veneen geometrian 1 tai 2 paikkaan.
# Ajetaan geometry-kansiosta.
# Parametrit: <ekan veneen paikka> <tokan veneen paikka> <kulma>
	
# $1 = FIRST_TRANSLATION
# $2 = SECOND_TRANSLATION
# $3 = BOAT_ANGLE

	echo "${funcstack[0]}: Moving boats to match setup in $(pwd)"
	if [ $# -ne 3 ]; then
		help
		return 1
	fi
	if [ ! -f boat.stl ]; then
		# Tässä vaiheessa OK kaataa ohjelma eikä tehdä omia päätöksiä make_boatin kutsumisesta.
		echo -e "${funcstack[0]}: FATAL: boat.stl does not exist."
		return 1
	fi
	
	echo "${funcstack[0]}: boat_setup: Moving boat 1 to ($1), boat2 ($2) wrt to boat 1, angle $3 degrees, make single? $4"
	
	surfaceTransformPoints "translate=($1)" boat.stl boat1.stl
	sed "s/hull/hull1/g;s/mainsail/mainsail1/g;s/jib/jib1/g" boat1.stl >> boats.stl

	surfaceTransformPoints "translate=($2)" boat.stl boat2.stl
	sed "s/hull/hull2/g;s/mainsail/mainsail2/g;s/jib/jib2/g" boat2.stl >> boats.stl

# Tuleva nopeus on positiivisesta x-suunnasta negatiiviseen x-suuntaan.
# Tämän kulman saa laskettua syöttmällä haluamansa parametrit
# apu/compute_inlet_profile.py skriptiin. Näissä simulaatioissa se on kaikissa
# 20 astetta sillä tuulen ja veneen vauhti on sama ja todellinen kulma niiden
# välillä 40 astetta.
	surfaceTransformPoints "Rz=-$3" boats.stl boats.stl

#Veneen tulee olla osin veden alla.
	surfaceTransformPoints "translate=(0 0 -0.7)" boats.stl boats.stl
}






# Katotaan että verkot on varmasti olemassa
#clean_meshes
#make_meshes

#clean_cases
make_cases

