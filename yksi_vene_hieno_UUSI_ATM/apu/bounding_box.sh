FILE=constant/geometry/purjevene.stl

# Find minimum and maximum vertex xyz coordinates from a given STL.

sed -n "/^vertex/p" $FILE | cut -d' ' -f2 | sort -n  | head -1 | perl -nl -MPOSIX -e 'print floor($_);' 
sed -n "/^vertex/p" $FILE | cut -d' ' -f2 | sort -nr | head -1 | perl -nl -MPOSIX -e 'print ceil($_);' 
sed -n "/^vertex/p" $FILE | cut -d' ' -f3 | sort -n  | head -1 | perl -nl -MPOSIX -e 'print floor($_);' 
sed -n "/^vertex/p" $FILE | cut -d' ' -f3 | sort -nr | head -1 | perl -nl -MPOSIX -e 'print ceil($_);' 
sed -n "/^vertex/p" $FILE | cut -d' ' -f4 | sort -n  | head -1 | perl -nl -MPOSIX -e 'print floor($_);' 
sed -n "/^vertex/p" $FILE | cut -d' ' -f4 | sort -nr | head -1 | perl -nl -MPOSIX -e 'print ceil($_);' 
