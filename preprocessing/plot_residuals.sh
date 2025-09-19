#!/bin/sh
echo "plotataan residuaalit"
CASE_DIR="leebow1.RAS"
mkdir -p logs
foamLog log.txt	#koostaa logs-tiedoston 
pkill -x gnuplot    #sulkee ensiksi kaikki vanhat gnuplot ikkunat (ja prosessit)
gnuplot -p <<EOF    #-p meinaa ettei suljeta seuraavia ikkunoita heti vaan se suljetaan manuaalisesti

set log y
set grid
p 'logs/Ux_0' t 'U' w l,\
'logs/Uy_0' t 'V' w l,\
'logs/Uz_0' t 'W' w l,\
'logs/p_0' t 'p' w l,\
'logs/k_0' t 'k' w l,\
'logs/omega_0' t 'omega' w l



#Noste- ja vastuskertoimen plottaaminen

# Mä luulen että teen nää mieluummin johonki postprosessointi pyyttoniin ku menee iteltä sen verra nopeemmi tähä gnuplottii verrattuna :D


#Tommin jutut (sillä oli vain voimat tallennettuna)

#reset
#rho = 1000.
#V = 7.5
#R = 1.
#A = 0.25*pi*R**2
#CD(D) = D/(0.5*rho*V**2*A)
#se grid


#p "< sed s/[\\\(\\\)]//g $CASE_DIR/postProcessing/residuals/0/residuals.dat" u 1:(CD(\$2+\$5)) not w l
EOF
