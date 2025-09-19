#!/usr/bin/zsh
# The idea is that this script loops through the needed fields, 
# gets the dimensions etc. from the old files and updates it with
# new patches automatically.
# for field in 0.orig/*; do ./create_initial.sh $(basename $field) > 0.new/$(basename $field); done
if [ ! $# -gt 0 ]; then
	echo -e "usage: ./create_initial.sh 0-folder"
	exit
fi

f=$1

sed '/boundaryField/,$d' 0.orig/$f

echo "boundaryField"
echo "{"

sed -e "1,17d"\
	-e "/nFaces\|startFace\|inGroups\|(\|)\|^\/\//d"\
	-e "s/patch\|wall/.../g" constant/polyMesh/boundary

echo "}"
echo ""
echo "// ************************************************************************* //"
