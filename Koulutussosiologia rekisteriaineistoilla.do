**************************************************************
***********KOULUTUSSOSIOLOGIAA REKISTERIAINEISTOILLA**********
**********************KIRJALUKU (2026)************************
***********ELINA KILPI-JAKONEN & JANI EROLA*******************
*Osa koulutuskoodeista perustuu Irene Prixin aiempaan koodiin*
**************************************************************

/*
Olemme kirjaluvussamme (Kilpi-Jakonen & Erola, 2026) esitelleet käytännön 
esimerkin siitä, miten rekisteriaineistoja yhdistetään ja analysoidaan koulutuksen 
lisukupolvisuuden tutkimuksessa. Tässä tiedostoissa esittelemme esimerkin vielä 
tarkemmin, jotta sitä voidaan hyödyntää opetuksessa ja itseopiskelussa. 

Esimerkissä yhdistämme lasten ja heidän vanhempiensa tutkintotietoja sekä lasten 
ylioppilaskirjoitustietoja vuosina 1952–1992 syntyneiltä. Näillä tiedoilla 
vastataan kysymykseen siitä, missä määrin vanhempien koulutustaso selittää 
ylioppilaiden korkeakouluttautumista, selittääkö eroa ylioppilaskirjoitusten 
äidinkielen kokeen arvosanat ja minkälaista ajallista muutosta on tapahtunut. 
Tulosten perusteella ylisukupolvinen eriarvoisuus siirtymissä lukioista 
korkeakouluihin väheni 1970-luvulla syntyneiden keskuudessa, mutta on sen jälkeen 
pysynyt tasaisena. Eriarvoisuutta on edelleen havaittavissa, vaikka äidinkielen 
arvosana vakioitaisiin. Tämä viittaa siihen, että perhetaustaerot eivät selity 
kyky- tai osaamiseroilla. 

Ensin määrittelemme kansiopolut sekä valmisaineistoihin että omiin kansioihimme.

On myös hyvä huomioida, että aineisto (ja koodit) perustuvat Tilastokeskuksen 
vanhoihin (vuonna 2026 poistuviin) aineistoihin ja yksilötunnisteena on shnro
(ei hid_e)
*/

global data_ytl "D:\ready-made\CONTINUOUS\EDUC_YTL_C"
global data_folk "D:\ready-made\CONTINUOUS\FOLK_PERUS_C"
global data_educ "D:\ready-made\CONTINUOUS\EDUC_TREK_C"
global data "XXX"
global output "XXX"


/*
Otoksen määrittely: syntymäkohortit 1952–1992

Kohorttirajaustamme määrittävät kaksi päätekijää: yhtäältä se, mitkä vuodet ovat 
rekisteristä saatavilla, ja toisaalta se, minkä ikäisenä haluamme koulutusta tutkia.  

Alkupisteeksi otimme 1952 syntyneet. Ylioppilaskirjoitusten tulokset ovat olemassa 
rekistereissä vuodesta 1967 alkaen. Kirjaluvussamme aloitimme tarkastelumme 
kuitenkin vasta vuoden 1970 ylioppilaskirjoituksista. Tämä on toisaalta siksi, 
että arvosanajärjestelmä muuttui vuonna 1970, mutta myös siksi, että rekisterissä 
vuodelle 1969 on huomattavasti vähemmän kirjoittajia kuin muina vuosina, joten 
rekisterissä on mitä ilmeisimmin puuttuvia tietoja. Koska 1970 ylioppilaaksi 
kirjoittaneet ovat pitkälti aikaisintaan 1952 syntyneitä, aloitimme seurantamme 
tästä syntymäkohortissa. Kohorttirajauksemme on myös siinä mielessä perusteltu, 
että lasten ja vanhempien linkitykset ovat saatavilla kohtuullisen kattavasti 
vasta 1950-luvulla tai myöhemmin syntyneille. 

Lukumme kirjoitusajankohtana uusimmat käytössämme olevat koulutustiedot olivat 
vuodelta 2022. Päätimme tutkia korkeakoulusta valmistumista viimeistään 3
0-vuotiaana, mikä on muutama vuosi enemmän kuin mediaanivalmistumisikä 
suomalaisista korkeakouluista. Lopetimme siis seurantamme vuonna 1992 syntyneisiin, 
jotka olivat 30-vuotiaita vuonna 2022. Aineistoomme ei tullut henkilöitä, jotka 
eivät asuneet Suomessa 30-vuotiaana eikä heitä, joilla ei ollut elossa olevaa 
(tai Suomessa asuvaa) vanhempaa sinä vuonna, kun mittasimme vanhempien koulutustason 
(ks. alla). Analyysivaiheessa rajasimme myös tutkittavien joukon Suomessa 
syntyneisiin suomalaistaustaisiin (Tilastokeskuksen syntyp2-muuttujan avulla). 
Tämä tarkoittaa sitä, että vähintään yksi henkilön vanhemmista on Suomessa syntynyt. 
Teimme tämän erityisesti sen takia, että maahanmuuttajavanhempien koulutustiedot 
ovat rekistereissä puutteelliset.
*/


*****************Kohortit kokonaisuudessaan ja heidän tutkintonsa************
****Ikä 30 v.
*Aloitetaan väestölaskennoista
use "D:\ready-made\FOLK_vl_7085\vl7085.dta"
keep if syntyv>=1952 & syntyv<=1992
gen ika = vuosi-syntyv
keep if ika>=20 // ei tarvita lapsuusvuosia, myöhemmin tiputetaan vielä enemmän
keep shnro vuosi ika ktutk syntyv saikavv
save $data\cohort.dta, replace
*Lisätään mukaan vuositason rekisterit
forvalues x = 1987/2022{
	append using "$data_folk\folk_perus_`x'_1.dta", keep(shnro vuosi ika ututku_aste yotutk syntyv syntyp2 suorv) force 
	keep if syntyv>=1952 & syntyv<=1992
}
drop ika 
gen ika = vuosi-syntyv
destring syntyp2, replace
bysort shnro: egen syntyp = min(syntyp2) // koska jonkin verran vuositason vaihtelua

/*
Korkeakoulutustietojen kasaaminen

Meillä on vuositason tiedot korkeimmasta koulutuksesta vuodesta 1987 alkaen. 
Tästä syystä käytämme vuoden 1985 väestölaskentaa vanhimpien kohorttien 
tutkintotietoihin. Vuosina 1952–1954 syntyneiltä koulutustieto poimitaan siis 
hieman vanhempana kuin tasan 30-vuotiaana, samoin kuin vuonna 1956 syntyneiltä 
(vuoden 1987 tieto eli 31-vuotiaana). Lähdimme siis kasaamaan aineistoa ensin 
väestölaskennoista ja sitten FOLK perus -aineistosta.
*/

*Koulutustieto kun vähintään 30 v. (tarkoitus käyttää vanhoilta kohorteilta tietoa saikavv:stä ja suorv:stä mutta voisi tiputtaa pois myös oikeita tietoja, jos suorittanut esim. lisensiaatin); 1952 = 33 v.
gen vuosi_30 = syntyv+30
replace vuosi_30 = 1985 if vuosi_30 >= 1982 & vuosi_30<=1984  
replace vuosi_30 = 1987 if vuosi_30 == 1986 
keep if vuosi_30==vuosi
compress
save $data\cohort.dta, replace

/*
FOLK-perusaineistosta saimme tutkintotiedot ututku_aste-muuttujalla mutta käytämme 
mieluummin EDUC-tutkintorekistereiden tarkempia tietoja (myös väestölaskennassa 
on tarkemmat tiedot). Niiden avulla luokittelimme pois korkeakoulutettujen joukosta 
ammatillisen korkea-asteen tutkinnot (pääasiassa erilaisia insinöörejä) sekä 
muutamat muut tutkinnot, jotka ututku_aste-muuttujassa määrittyvät korkeakoulutettuihin 
(luokkaan 6) mutta eivät ole varsinaisia korkeakoulututkintoja 
(ks. https://koulutusluokitus.fi/). Ensin yhdistimme tutkintotiedot aineistoomme.
*/

***Korkeakoulutus kahdella tavalla: ututku_aste vähintään 6 ja tarkempien koulutuskoodien avulla pelkästään korkeakoulututkinnot (ei ammatillista korkea-astetta)
*Otetaan vuosille 1987 eteenpäin myös tarkempi koulutuskoodi
merge 1:1 shnro vuosi using "D:\ready-made\FOLK_tutk_8800a\folk_19872000_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master)
merge 1:1 shnro vuosi using "D:\ready-made\FOLK_tutk_0110a\folk_20012010_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master match_update) update force
merge 1:1 shnro vuosi using "D:\ready-made\FOLK_tutk_11a\folk_20112019_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master match_update) update force
forvalues x = 2020/2022{
	merge m:m shnro vuosi using "$data_educ\educ_trek_`x'.dta", keep(match master match_update) keepusing(koulk) update force nogen
	} // näille vuosille nyt useampi tutkinto

*Ensimmäinen tapa: tuloksena kktut-muuttuja
gen kktut = (ututku_aste == "6"  | ututku_aste == "7" | ututku_aste == "8") // vuositason rekistereistä (FOLK_PERUS_C)
destring ktutk, replace // väestölaskennoista
gen edu_3digit= int(ktutk/1000) 
recode edu_3digit (301/599 = 1 "sec and low tertiary") (611/899 = 2 "poly + uni"), gen(edu)
recode edu (2 = 1) (else = 0), gen(kktut_vl)
replace kktut = 1 if kktut_vl==1

*Toinen tapa: tuloksena  kktut2-muuttuja
recode edu_3digit (301/599 653 654 = 1 "sec and low tertiary") (611/652 655/899 = 2 "poly + uni"), gen(edu2) // väestölaskennoista
replace edu2=1 if inlist(ktutk, 613952, 662551, 662552, 662599, 662999, 682401, 682499, 719952, 719953) 
recode edu2 (2 = 1) (else = 0), gen(kktut_vl2)

destring koulk, replace // vuositason rekistereistä (EDUC_TREK_C)
gen edu_3digit2 = int(koulk/1000) 
recode edu_3digit2 (301/599 653 654 = 1 "sec and low tertiary") (611/652 655/899 = 2 "poly + uni"), gen(edu3)
replace edu3=1 if inlist(koulk, 613952, 662551, 662552, 662599, 662999, 682401, 682499, 719952, 719953) 
recode edu3 (2 = 1) (else = 0), gen(kktut2)
replace kktut2 = 1 if kktut_vl2==1

bys shnro: egen kktut_max = max(kktut2) // koska EDUC_TREK_C tuo kaikki tutkinnot
keep if kktut_max==kktut2
*bysort shnro: egen obs = max(_n) // tarkistus
bysort shnro: drop if _n>1 // jotta saadaan vain yksi per henkilö
drop kktut_max 

*Uudelleennimeämiset, jotta voidaan tuoda vanhempien tiedot aineistoon
rename ututku_aste ututku_id
rename ktutk ktutk_id
rename koulk koulk_id
rename syntyv kohortti
save $data\cohort.dta, replace

/*
Vanhempien koulutustiedot

Jotta voimme linkittää vanhempien koulutustiedot, täytyi meidän ensin linkittää 
vanhempien pseudotunnisteet lasten pseudotunnisteisiin. 
*/

merge 1:1 shnro using "D:\ready-made\FOLK_laps_70a\folk_19702020_tua_laps21_1.dta" , keep(match master) keepusing(shnro_m shnro_f)
rename _merge vanhemmat 

/*
Vanhempien koulutustiedon otimme siltä vuodelta, kun henkilö (lapsi) on 18-vuotias. 
Vanhimmissa kohorteissa käytimme vuosien 1970, 1975, 1980 ja 1985 väestölaskentoja 
siten, että tiedot otettiin lähimmältä väestölaskentavuodelta ennen 18. ikävuotta 
(eli 14–18-vuotiaana). Ensin määrittelimme, miltä vuodelta kullekin henkilölle 
vanhempien tiedot tuodaan.
*/

gen vuosi_18 = kohortti+18
replace vuosi_18 = 1970 if vuosi_18>=1971 & vuosi_18<=1974
replace vuosi_18 = 1975 if vuosi_18>=1976 & vuosi_18<=1979
replace vuosi_18 = 1980 if vuosi_18>=1981 & vuosi_18<=1984
replace vuosi_18 = 1985 if vuosi_18==1986
rename vuosi vuosi_oikea
rename vuosi_18 vuosi
compress
save $data\cohort.dta, replace

/*
Sitten toimme äidin tiedot FOLK perus -aineistosta, EDUC tutkinto -aineistosta 
sekä väestölaskennoista.

Tämän jälkeen nimesimme uudelleen äitiin liittyvät muuttujat ja toimme isän tiedot. 
Käytimme myös vanhempien koulutuksen luokitteluun kuusinumeroista koulutuskoodia 
ja muokkasimme kaksiluokkaisen muuttujan, joka erottelee sen perusteella, onko 
vähintään yksi vanhemmista suorittanut korkeakoulututkinnon. Koska tutkintotiedot 
on vain perusasteen jälkeen suoritetuista tutkinnoista, on aineistoa muokatessa 
tärkeä varmistua siitä, tarkoittaako puuttuva tieto sitä, että vanhempi on 
suorittanut vain perusasteen vai sitä, että vanhempi ei ole aineistossa lainkaan. 
Yleensä helpointa on käyttää apumuuttujana vanhempien pääasiallista toimintaa 
(ptoim1): vanhemmat, joilla on tieto pääasiallisesta toiminnasta muttei tietoa 
tutkinnoista, luokitellaan ei-korkeakoulutetuiksi. Vuoden 1975 väestölaskennassa 
ei ole tietoa pääasiallisesta toiminnasta, joten toisena apumuuttujana käytimme 
vanhempien syntymävuotta (emme voineet käyttää tätä muuttujaa vuodelle 1970, 
koska tässä väestölaskennassa on henkilöitä, joilla on puuttuva syntymävuosi, 
vaikka he ovat aineistossa muuten). 
*/

rename shnro shnro_id
rename shnro_m shnro
forvalues x = 1987/2010{
	merge m:1 shnro vuosi using "$data_folk\folk_perus_`x'_1.dta", keep(match master match_update) keepusing(ututku_aste ptoim1 syntyv) update force nogen
		}
merge m:1 shnro vuosi using "D:\ready-made\FOLK_tutk_8800a\folk_19872000_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master)
merge m:1 shnro vuosi using "D:\ready-made\FOLK_tutk_0110a\folk_20012010_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master match_update) update force
merge m:m shnro vuosi using "D:\ready-made\FOLK_vl_7085\vl7085.dta", keepusing(ktutk ptoim1 syntyv) keep(match master match_update) update nogen
rename shnro shnro_m
rename ututku_aste ututku_m
rename ktutk ktutk_m
rename koulk koulk_m
rename ptoim1 ptoim_m
rename syntyv syntyv_m

rename shnro_f shnro
forvalues x = 1987/2010{
	merge m:1 shnro vuosi using "$data_folk\folk_perus_`x'_1.dta", keep(match master match_update) keepusing(ututku_aste ptoim1 syntyv) update force nogen
	}
merge m:1 shnro vuosi using "D:\ready-made\FOLK_tutk_8800a\folk_19872000_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master)
merge m:1 shnro vuosi using "D:\ready-made\FOLK_tutk_0110a\folk_20012010_tua_tutk21tot_1.dta", keepusing(koulk) nogen keep(match master match_update) update force
merge m:m shnro vuosi using "D:\ready-made\FOLK_vl_7085\vl7085.dta", keepusing(ktutk ptoim1 syntyv) keep(match master match_update) update nogen
rename shnro shnro_f
rename ututku_aste ututku_f
rename ktutk ktutk_f
rename koulk koulk_f
rename ptoim1 ptoim_f
rename syntyv syntyv_f
rename vuosi vuosi_18
save $data\cohort.dta, replace

*Korkeakoulutuksen koodaukset samoin kuin lapsille
foreach par in m f{
*Ensimmäinen tapa
gen kktut_`par' = (ututku_`par' == "6"  | ututku_`par' == "7" | ututku_`par' == "8") 
destring ktutk_`par', replace 
gen edu_3digit_`par'= int(ktutk_`par'/1000) 
recode edu_3digit_`par' (301/599 = 1 "sec and low tertiary") (611/899 = 2 "poly + uni"), gen(edu_`par')
recode edu_`par' (2 = 1) (else = 0), gen(kktut_vl_`par')
replace kktut_`par' = 1 if kktut_vl_`par'==1

*Toinen tapa
recode edu_3digit_`par' (301/599 653 654 = 1 "sec and low tertiary") (611/652 655/899 = 2 "poly + uni"), gen(edu2_`par')
replace edu2_`par'=1 if inlist(ktutk_`par', 613952, 662551, 662552, 662599, 662999, 682401, 682499, 719952, 719953) 
recode edu2_`par' (2 = 1) (else = 0), gen(kktut_vl2_`par')

destring koulk_`par', replace
gen edu_3digit2_`par' = int(koulk_`par'/1000)
recode edu_3digit2_`par' (301/599 653 654 = 1 "sec and low tertiary") (611/652 655/899 = 2 "poly + uni"), gen(edu3_`par')
replace edu3_`par'=1 if inlist(koulk_`par', 613952, 662551, 662552, 662599, 662999, 682401, 682499, 719952, 719953) 
recode edu3_`par' (2 = 1) (else = 0), gen(kktut2_`par')
replace kktut2_`par' = 1 if kktut_vl2_`par'==1
}
*Ensimmäiseen perustuva, vanhempien tiedot yhdistävä 
gen kktut_par = (kktut_f==1 | kktut_m==1)
*Tämä olettaa, että ei ole varsinaisia puuttuvia tietoja (ts. kaikilla on vähintään yksi vanhempi elossa/Suomessa, kun on 18 v.)
*Poistetaan siis aineistosta ne, joilla näin ei ole. Helpointa on yleensä käyttää p_toim-muuttujaa mutta tässä käytetään myös vanhempien syntymävuotta
*Vuonna 1970 on henkilöitä, joilla on puuttuva syntymävuosi, mutta ptoim1 olemassa
*Vuodelta 1975 ei ole ptoim1 muuttujaa
replace kktut_par = . if ptoim_m=="" & ptoim_f=="" & vuosi_18==1970
replace kktut_par = . if syntyv_m==. & syntyv_f==. & vuosi_18>=1975
*Toinen
gen kktut2_par = (kktut2_f==1 | kktut2_m==1)
replace kktut2_par = . if ptoim_m=="" & ptoim_f=="" & vuosi_18==1970
replace kktut2_par = . if syntyv_m==. & syntyv_f==. & vuosi_18>=1975

compress
save $data\cohort.dta, replace

*Aineiston tarkistus ja siivous
duplicates drop
rename shnro_id shnro
bysort shnro: egen obs = max(_n)  // 12 henkeä jolla jostain syystä jomalla kummalla vanhemmista kaksi tietoa väestölaskennoista, ei kuitenkaan muuta tässä tarvittavia tietoja
bysort shnro: drop if _n==2
rename ika ika_oikea

/*
Ylioppilaskirjoitusten arvosanat

Kuten yllä mainittu, analysoimme ylioppilaskirjoituksia vuodesta 1970 alkaen. 
Koska ylioppilaskokeita voi suorittaa eri-ikäisenä (myös varsinaiseksi ylioppilaaksi 
valmistumisen jälkeen), päätimme tässä tutkimuksessa rajata kokeet korkeintaan 
25-vuotiaana suoritettuihin (tässä yhteydessä vuoteen 2017 asti). Käsittelimme 
siis ylioppilastutkintorekistereitä siten, että linkitimme kokeen suorittamisvuodelta 
(tai lähimmältä aiemmalta väestölaskentavuodelta) tiedon syntymävuodesta. Koska 
tämä ei vielä antanut kaikille syntymävuotta, teimme sen vielä toiseen kertaan 
suorittamisvuotta edeltävältä vuodelta (tai mahdolliselta aiemmalta väestölaskentavuodelta). 
Tästä huolimatta oli pieni määrä kokeiden suorittaneilta, joille emme pystyneet 
määrittelemään kokeen suorittamisikää. Osa näistäkin päätyi kuitenkin vielä 
otokseemme mukaan, kun yhdistimme ylioppilaskoeaineiston koko kohorttia koskevaan 
aineistoon.

Käytimme tässä pelkästään äidinkielen arvosanaa; tämä voi olla suomen, ruotsin, 
suomi toisena kielenä, ruotsi toisena kielenä, inarinsaame, pohjoissaame tai 
koltansaame. Äidinkieli on ainut koe, joka on pysynyt pakollisena koko tarkastelemamme 
ajanjakson ajan. Henkilöille, joille löytyi useampi hyväksytty arvosana, käytimme 
korkeinta arvosanaa (kuitenkin alle 25-vuotiaana suoritetusta kokeesta). 
Ylioppilaskokeiden arvosanat harmonisoimme siten, että vuodesta 1996 käytössä 
ollut eximia yhdistettiin laudaturiin. 
*/

*************Ylioppilastutkintoaineistot*******************
*Vanhemmat aineistot: 1970–1989
*Aineistojen kasaaminen
use $data_ytl\ytl_1967_1971.dta, clear
keep if vuosi=="1970" | vuosi=="1971"
keep if shnro!=""
keep shnro vuosi aine1_arvosana // aine1 äidinkieli kaikille
duplicates drop // muutama jäljellä, joilla useampi eri arvosana
save $data\temp_ytl_old1.dta, replace
use $data_ytl\ytl_1972_1980.dta, clear
keep if shnro!=""
keep shnro vuosi aine1_arvosana // aine1 äidinkieli kaikille
duplicates drop // paljon jäljellä, joilla useampi eri arvosana
save $data\temp_ytl_old2.dta, replace
use $data_ytl\ytl_1981_1989.dta, clear
keep if shnro!=""
keep shnro vuosi aine1_arvosana // aine1 äidinkieli kaikille
duplicates drop // paljon jäljellä, joilla useampi eri arvosana
save $data\ytl_old.dta, replace
append using $data\temp_ytl_old1.dta
append using $data\temp_ytl_old2.dta
*Perusmuuttujat
gen grade_n = . // arvosanamuuttuja
replace grade_n = 0 if aine1_arvosana=="I" | aine1_arvosana=="I+" | aine1_arvosana=="I-" | aine1_arvosana=="I="
replace grade_n = 2 if aine1_arvosana=="A"
replace grade_n = 3 if aine1_arvosana=="B"
replace grade_n = 4 if aine1_arvosana=="C"
replace grade_n = 5 if aine1_arvosana=="M"
replace grade_n = 6 if aine1_arvosana=="L"
drop if grade_n==.
drop aine1_arvosana
duplicates drop
destring vuosi, replace
compress
save $data\ytl_old.dta, replace

*Uudemmat aineistot: 1990–2016
use $data_ytl\YTL_19901999_tua_results17_1.dta
keep if exam=="A" | exam=="A5" | exam=="O" | exam=="O5" | exam=="Z" | exam=="W"  | exam=="I" // eri äidinkielen kokeiden vaihtoehdot
keep examination exam grade participation shnro
save $data\temp_ytl_new.dta, replace
use $data_ytl\YTL_20002016_tua_results17_1.dta
keep if exam=="A" | exam=="A5" | exam=="O" | exam=="O5" | exam=="Z" | exam=="W"  | exam=="I"
keep examination exam grade participation shnro
save $data\ytl_new.dta, replace
append using $data\temp_ytl_new.dta
drop if shnro==""
*Perusmuuttujat
gen grade_n = . // arvosanamuuttuja
replace grade_n = 0 if grade=="I" | grade=="I+" | grade=="I-" | grade=="I="
replace grade_n = 2 if grade=="A"
replace grade_n = 3 if grade=="B"
replace grade_n = 4 if grade=="C"
replace grade_n = 5 if grade=="M"
replace grade_n = 6 if grade=="L" | grade=="E"
drop if grade_n==.
drop grade
duplicates drop
egen vuosi1 = ends(examination), head punct(K) // kevät ja syksy -indikaattorit pois
egen vuosi = ends(vuosi1), head punct(S)
drop vuosi1 
destring vuosi, replace
compress
save $data\ytl_new.dta, replace 

*Laitetaan yhteen ja katsotaan, että on max 25 v.
append using $data\ytl_old.dta
duplicates drop
save $data\ytl_combined.dta, replace
*Tuodaan kirjoitusvuodelta (tai sitä edeltävältä vuodelta) syntymävuosi – mutta ennen vuotta 1987 kirjoittaneilta väestölaskennoista
gen vuosi_oikea = vuosi // laitetaan oikea vuosi muistiin
replace vuosi = 1970 if vuosi_oikea <= 1974
replace vuosi = 1975 if vuosi_oikea >= 1975 & vuosi_oikea <= 1979
replace vuosi = 1980 if vuosi_oikea >= 1980 & vuosi_oikea <= 1984
replace vuosi = 1985 if vuosi_oikea >= 1985 & vuosi_oikea <= 1986
merge m:m shnro vuosi using "D:\ready-made\FOLK_vl_7085\vl7085.dta", keepusing(syntyv) keep(match master) nogen
forvalues x = 1987/2017{
	merge m:1 shnro vuosi using "$data_folk\folk_perus_`x'_1.dta", keep(match master match_update) keepusing(syntyv) update force nogen
}
drop vuosi
gen vuosi = vuosi_oikea - 1 // tehdään sama edeltävälle vuodelle
replace vuosi = 1970 if vuosi_oikea<=1979
replace vuosi = 1975 if vuosi_oikea>=1980 & vuosi_oikea<=1984
replace vuosi = 1980 if vuosi_oikea>=1985 & vuosi_oikea<=1986
replace vuosi = 1985 if vuosi_oikea==1987 
merge m:m shnro vuosi using "D:\ready-made\FOLK_vl_7085\vl7085.dta", keep(match master match_update) keepusing(syntyv) update force nogen
forvalues x = 1987/2016{
	merge m:1 shnro vuosi using "$data_folk\folk_perus_`x'_1.dta", keep(match master match_update) keepusing(syntyv) update force nogen
}
save $data\ytl_combined.dta, replace // 1,931 ei syntymävuotta
bysort shnro: egen syntyv_max = max(syntyv) // auttaa muutamaan, nyt 1,836 puuttuu (1,674 henkeä)
gen ika = vuosi_oikea - syntyv_max
drop if ika > 25 & ika<. // pidetään vain ne, jotka suorittaneet kokeen max. 25 v.
bysort shnro: egen grade_max = max(grade_n) 
keep if grade_n==grade_max // pidetään vain korkein arvosana
keep shnro vuosi vuosi_oikea grade_max syntyv ika
duplicates drop 
bysort shnro: egen vuosi_min = min(vuosi_oikea)
keep if vuosi_min==vuosi_oikea // nyt vain yksi per henkilö (ensimmäinen kerta kun sai korkeimman arvosanan)
keep if [syntyv>=1952 & syntyv<=1992] | syntyv==. // kohorttitarkistus
drop vuosi_min vuosi
rename vuosi_oikea vuosi_kirj
save $data\ytl_combined.dta, replace // 1,2 miljoonaa, joista 1,726 puuttuu syntyv

*Yhdistetään nyt ylioppilaskirjoitustiedot koko kohorttiin
use $data\cohort.dta, clear
merge 1:1 shnro using $data\ytl_combined.dta, keep(match master) keepusing(grade_max vuosi_kirj ika)
gen yokoe = (grade_max>1 & grade_max<.)
rename ika ika_kirj // 759 henkeä puuttuu ikä vaikka on yokoe
gen ika_kirj2 = vuosi_kirj-kohortti
replace yokoe = 0 if ika_kirj2>30 // 10 henkeä ei-kirjoittaneisiin, 5 henkeä kirjoittanut 26–28 v.
save $data\cohort.dta, replace

**************Analyysit*******************

set dp comma
keep if syntyp==11

*Deskriptiivinen kuvio
tab kohortti yokoe, row nofreq
tab kohortti kktut2, row nofreq
tab kohortti kktut2 if yokoe==1, row nofreq

*Maininta tekstissä
tab kohortti kktut2 if yokoe==0, row nofreq

*Vanhempien koulutustaustan mukaan
tab kohortti kktut2_par, sum(yokoe) nost nofre
*tab kohortti kktut2_par, sum(kktut2) nost nofre
tab kohortti kktut2_par if yokoe==1, sum(kktut2) nost nofre

*Koulutustaustan mukainen ero ennen ja jälkeen arvosanojen vakioimisen
*Kokonaisuudessaan
reg kktut2 kktut2_par i.kohortti if yokoe==1
reg kktut2 kktut2_par i.kohortti i.grade_max if yokoe==1
*Kohorttikohtaisesti
reg kktut2 kktut2_par##kohortti if yokoe==1
margins, dydx(kktut2_par) at(kohortti=(1952(1)1992))
reg kktut2 kktut2_par##kohortti i.grade_max if yokoe==1
margins, dydx(kktut2_par) at(kohortti=(1952(1)1992))


/*****Kirjaluvun viite*****
Kilpi-Jakonen, E., & Erola, J. (2026). 'Koulutussosiologista tutkimusta suomalaisilla rekisteripohjaisilla aineistoilla' teoksessa J. Varjo, T. Civil-Hirvonen, M. Kalalahti, & H. Kinnari (toim.) Koulutussosiologian metodologiat ja tutkimusmenetelmät. Tampere University Press. https://doi.org/10.61201/75x3my90
