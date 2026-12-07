# Megfigyelő, bossválasztás és panelteszt

CSOPORTKIOSZTÁSOK
A Raidkiosztás lapon kiválasztható az aktuális instance vagy egy másik zóna előnézete. Harc előtt partyban minden tag, raidben a vezető és az assistok szerkeszthetnek. Egyidejű változtatáskor az állapotjelzés kéri a friss terv ellenőrzését. A HC dungeon kiválasztott bossánál látható a mechanikához rendelt képesség. Az 5 fős mintában a kiosztás gyakorolható.

MEGTEKINTÉS ÉS KÉRÉSEK
A PallyPower adatai RL/assist nélkül is láthatók. A frissítés natív adatot kér; szerkesztési jogot nem ad. A Raidkiosztás lapon az RL / Player mód a kiosztást és a hívásokat is szűri. A DBM / Megjelenítés lapon külön warning-szűrőt választhatsz. Utóbbinál a kiadó neve is megjelenik. A vezérlőikonok rangtól függetlenül mutatják a kész állapotot, darabszámot és CD-t; kérést csak jogosult küldhet.

KÖVETKEZŐ BOSS
Csak ikonok + Bossnév rámutatáskor: kapcsolható név a tooltipben. A kis N/HC gomb a tervezett nehézség: harc előtt RL/assist módosíthatja, a tagok csak látják. K:N / K:HC a megfigyelt ölés, a tervtől függetlenül. Ez nem váltja az instance nehézségét vagy az éles időzítést. Külön 10/25 terv, a később csatlakozó is megkapja. ICC, ToC és Halion támogat HC-tervezést; az Ulduar hard mode nem Heroic nehézség. A jelvény izolált helyi/party paneltesztben is kipróbálható.

Raid bossok: ElvUI-sorok, ikonok, állítható ikon-/betű-/sorméret, oszlopok és csak ikonos nézet. 23 Classic/TBC/WotLK raid bosslistája; az új listákhoz nincs külön encounter-időzítési sablon. Kattintás betölti a kiosztás előnézetét; RL/assist megosztja a kijelölést. Más tag helyi előnézetet választhat. A Közös raidcél követése kapcsoló szabályozza a fogadást. A kijelölés nem indít harcot vagy időzítőt. N/HC: csak megfigyelt ölés, ismert instance-mentéshez kötve, különben az adott munkamenetben.

TESZT RAID NÉLKÜL
Panelteszt / szinkron > Helyi teszt indítása megnyitja a mintapaneleket. A meglévő Raidkiosztás > Raid választót követi minden mintapanel. Válassz 5/10/25 főt, encountert és tesztjátékost; a teszt indítása megtartja a kiválasztott raidet. Bosskattintás, minta-PallyPower cellamódosítás vagy vezérlőikon a helyi tesztfogadón fut át. DSAC: 30 mp CD teszt ellenőrzi a szürke ikont/darabszámot/kört; Ismét kész visszaállítja.
Két kliens: party, azonos új verzió, mindkét oldalon Partyteszt bekapcsolva. A partyvezető küld; az állapotsor fogadási visszaigazolást mutat. Panelteszt leállítása visszaadja az éles nézetet. A tesztcsomag csak mintát módosít, valódi PallyPower-kiosztást nem. A natív PallyPower-szinkron és encounterfelismerés külön éles integrációs próbát igényel.
