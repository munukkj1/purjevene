# TÄMÄ RAAPUSTUS TEKEE:
# Luo "inletU.txt" tiedoston, jossa ilmakehän rajakerrosprofiili veneen koordinaatistossa halutussa kulmassa ja halutuilla nopeuksilla.
#
#
#
#Vaatii toimiakseen inlet patchin X- ja Z-koordinaatit omissa tiedostoissaan "inletX.txt" ja "inletZ.txt". Nämä täytyy ainakin toistaiseksi hankkia manuaalisesti seuraavasti:

#	1. aja "postProcess -func writeCellCentres"     (huom. CentREs, ei centERs)
#		=> aikakansioissa on nyt Cx, Cy ja Cz tiedostot

#	2. Kopioi (tässä tapauksessa Cy ja Cz) kansioista oikeat inlet koordinaatit yllä mainittuihin "inletX.txt" ja "inletZ.txt" kansioihin. 

#	3. Aja tämä tiedosto (määrittele ensin: vene_vauhti, theta (eli veneen kulma), z_ref (korkeus jolla vene on mainitussa kulmassa tuuleen nähden) ja tuuli_vauhti)
#		=> saat "inletU.txt", "inletOmega.txt" ja "inletk.txt"

#	4. Mene 0-kansioon ja aseta inletille ehdoksi


#	inlet
#	{
#		type	fixedValue;
#		value	nonuniform List<vector>
#		[inlet face lukumäärä (montako riviä aiemmissa tekstitiedostoissa)]
#		(
#		( u1 v1 w1)
#		( u2 v2 w2 )
#		...
#		[yhteensä yhtä monta riviä kuin inlet faceja]
#		...
#		( uend vend wend)
#		)
#		;
#	}


#	Huom. Pisteiden järjestys on tietenkin tärkeä, mutta se menee oikein kun laittaa samaan järjestykseen kuin missä nuo Y- ja Z-koordinaatit alunperin olivat.

 

import numpy as np
import matplotlib.pyplot as plt

def plottaa_profiili(z_data,atm_U,atm_V,atm_W,title_text="",meri=False,kulma=0,vene_U = 0):
	#Apufunktio 3D profiilien plottaamiseen
	nollia = np.zeros(len(z_data))
	ax = plt.figure().add_subplot(projection="3d")
	ax.quiver(nollia,nollia,z_data,atm_U,atm_V,atm_W,color="red",length=1,arrow_length_ratio=0.1) 
	ax.set_xlabel("x"), ax.set_ylabel("y"), ax.set_zlabel("z")
	ax.set_title(title_text)
	ax.set_xlim(-12,0)
	ax.set_ylim(-5,5)
	plt.plot([-11.5, -11.5],[0,0],[0,6.3],color="black",lw=10)
	ax.text(-7,4,0,"SEA",fontsize=15,c="blue",zdir=(1,0,0))
	ax.text(-2,-0,4,r"$U_{inlet}$",fontsize=15,c="orange",zdir=(1,0,0),bbox=dict(facecolor="white"))
	ax.text(-11,0,7.5,r"$h_{boat}$",c="black",zdir=(-1,-1,0),fontsize=15)
	
	if meri:
		x_vec = np.linspace(-8,-8,10)
		y_vec = np.linspace(-6,6,10)
		nolla_vec = np.zeros(10)
		ax.quiver(x_vec,y_vec,nolla_vec,-np.cos(kulma)*vene_U,np.sin(kulma)*vene_U,nolla_vec,color="blue",length=1,arrow_length_ratio=0.2)
		
	

#Tuo yllämainitut koordinaatit inletille
x_data = np.loadtxt("inletX.txt")
y_data = np.loadtxt("inletY.txt")
z_data = np.loadtxt("inletZ.txt")

#Laske nopeusprofiili

theta = 40	#Todellinen kulma tuulen ja veneen suunnan välillä, siis kulma tuulen ja veneen suunnan välilä suhteessa (paikallaan olevaan) meren pintaan. Nollakulma tarkoittaa, että tuuli tulee suoraan edestä eli x-suunnasta ja positiivinen kiertosuunta on vastapäivään.

#Lasketaan aluksi profiilin itseisarvo korkeuden funktiona.
z_ref = 2.5	#Korkeus, jolla tuulen nopeus annetaan ja jolla veneen ja tuulen kulma (theta) ilmoitetaan.
tuuli_vauhti = 4	# m/s
kappa = 0.41		# von Karmanin vakio (joissain yhteyksissä käytetään myös 0.5 mutta 0.41 uudempi)
z0 = 0.0002			# "Aerodynamic roughness length" lähde: https://en.wikipedia.org/wiki/Roughness_length
u_fric = tuuli_vauhti*kappa/(np.log((z_ref + z0)/z0))     # u* eli "friction velocity"

atm_profiili = u_fric/kappa*np.log((z_data + z0)/z0)


# Oheinen palikka piirtää sen nopeusprofiilin ennen kääntämistä.
'''
plt.figure(1)
z_tarkka = np.linspace(0.0001*min(z_data),max(z_data),10000)
atm_profiili_tarkka = u_fric/kappa*np.log((z_tarkka + z0)/z0)
nollia = np.zeros(len(z_data))
plt.quiver(nollia,z_data,atm_profiili,nollia,angles="xy",scale_units="xy",scale=1,color="red")
plt.plot(atm_profiili_tarkka,z_tarkka,color="red")
plt.hlines(-0.03,xmin=0,xmax=8,color="blue",lw=2)
plt.xlim((0, 5))
plt.xlabel("U [m/s]")
plt.ylabel("z [m]")
#plt.title("{} m/s, at z= {} m".format(tuuli_vauhti,z_ref))
plt.title("Before co-ordinate transformation")
plt.vlines(5,ymin=0,ymax=6.3,color="black",lw=20)
plt.text(3,-0.5,"SEA",color="blue",fontsize=15)
plt.text(4.8,3,r"$h_{boat}$",color="black",fontsize=15)
plt.text(2,6,"ATM PROFILE",color="orange",fontsize=15,bbox=dict(facecolor="white"))
plt.gca().invert_xaxis()
plt.show()
'''




#Lasketaan nyt tuulivektori käännetyssä koordinaatossa (nopeus veden suhteen)
theta = theta * np.pi/180;	#Muunnos radiaaneihin
(atm_U, atm_V, atm_W) = (-np.cos(theta)*atm_profiili, -np.sin(theta)*atm_profiili, 0*atm_profiili)

#plottaa_profiili(z_data,atm_U,atm_V,atm_W,"käännetty")

#Muunnetaan tämä veneeseen kiinnitettyyn koordinaatistoon
vene_vauhti = 4		# m/s
(atm_U, atm_V, atm_W) = (atm_U-vene_vauhti, atm_V, atm_W)    #Tähän asti on oletettu että vene etenee x-suuntaan, joten veneen vauhti vaikuttaa vain x-koordinaattiin. Huom. jos vene etenee +x-suuntaan niin silloin eteen tulee miinus koordinaatistomuunnoksessa kuten yllä "atm_u-vene_vauhti"

#plottaa_profiili(z_data,atm_U,atm_V,atm_W,"käännetty + 4m/s")


#Simulaation helpottamiseksi haluamme, että nopeuden y-komponentti on positiivinen tai nolla korkeudesta riippuen, mutta ei negatiivinen. Tämä helpottaa reunaehtojen asettamista. Jotta ehto toteutuu, tulee meidän tarkastella nopeusprofiilin ylintä komponenttia ja kääntää se siten, että se on puhtaasti -x-suuntaan. Tällä samalla kulmalla (alfa) käännetään myös toki koko muuta profiilia.

#Kulma on triviaali laskea. "inletZ.txt" tiedostoa tarkastelemalla huomataan, että viimeiset Z arvot ovat suurimmat, joten näin ollen nopeusprofiilin viimeisin arvo (vähintäänkin) on korkein (suurin Z-arvo).

alfa = np.arctan(atm_V[-1]/atm_U[-1])

#Kierretään nopeusprofiilia kulmalla alfa. Nyt kiertäminen on hieman monimutkaisempaa, sillä profiili on jo valmiiksi kiertyneenä (ts. tulee ikään kuin neliömatriisilla kertominen).
(atm_U, atm_V, atm_W) = (atm_U*np.cos(alfa) + atm_V*np.sin(alfa), -atm_U*np.sin(alfa) + atm_V*np.cos(alfa), atm_W) 


#plottaa_profiili(z_data,atm_U,atm_V,atm_W,"käännetty x-suuntaiseksi")


#Nyt profiilin ylin kerros on x-suuntainen ja muu profiili on lähes x-suuntainen ja poikkeama on positiiviseen y-suuntaan. 

#seuraavaksi tulee miettiä, missä kulmassa veneen pitää olla, jotta referenssikorkeudella tuulen ja veneen nopeuden välinen kulma on theta. (Huom. theta on jo muutettu radiaaneihin!!)

U_siirretty = np.sqrt(tuuli_vauhti**2 + vene_vauhti**2 - 2*vene_vauhti*tuuli_vauhti*np.cos(np.pi-theta))	#Tuulen suuruus referenssikorkeudella SIIRRETYSSÄ (VENEEN) KOORDINAATISTOSSA

fii = np.arcsin(tuuli_vauhti*np.sin(np.pi-theta)/U_siirretty)	#Kulma jolla venettä tulee kääntää myötäpäivään x-akseliin nähden nyt kun tuuli tulee suoraan x-suunnasta (ainakin melkein). Tämän käännön jälkeen tuuli on referenssikorkeudella efektiivisesti annetussa kulmassa theta (esim. 40 astetta)

print("Käännä venettä (ylhäältä katsottuna) myötäpäivään {:.4f} astetta".format(fii*180/np.pi))
print("Vedenpinnan nopeudeksi asetettava ({:.4f} {:.4f} 0)".format(-np.cos(fii)*vene_vauhti,np.sin(fii)*vene_vauhti))
print("Vapaan virtauksen vauhti (ylävirrassa): {:.4f} m/s \n(käytetään voimakertoimien laskemisessa)".format(U_siirretty))

#Plotataan lopullinen profiili ja varmistetaan että näyttää fiksulta
plottaa_profiili(z_data,atm_U,atm_V,atm_W,"After co-ordinate transformation",meri=True,kulma=fii,vene_U = vene_vauhti)

plt.show()






# Lasketaan lisäksi omega ja k profiilit inletillä, lähde: https://www.openfoam.com/documentation/guides/latest/doc/guide-bcs-inlet-atm-atmBoundaryLayer.html
# Tässä tapauksessa kaavoissa oleva d=0

Cmu = 0.09
C1 = 0.0
C2 = 1.0

omega = u_fric/(kappa*np.sqrt(Cmu)*(z_data + z0))
k = u_fric**2/np.sqrt(Cmu)*np.sqrt(C1*np.log((z_data + z0)/z0) +C2)   # huom. C1=0 joten k on vakio


#Piirretään vielä omegankin profiili
plt.figure(3)
plt.plot(z_data,omega)
plt.ylabel("z [m]")
plt.xlabel(r"$\omega$" + " [1/s]")
plt.show()


#Tämä on hetkellisesti kommentoitu pois
'''
#Kirjoitetaan valmis profiili tiedostoon.
fileU = open("inletU.txt","w")
fileO = open("inletOmega.txt","w")
filek = open("inletk.txt","w")
for i in range(len(x_data)):
	fileU.write("({:.4f} {:.4f} {:.4f}) \n".format(atm_U[i], atm_V[i], atm_W[i]))
	fileO.write("{:.4f} \n".format(omega[i]))
	filek.write("{:.4f} \n".format(k[i]))
fileU.close()
	
'''
