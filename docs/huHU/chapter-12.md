# 8. Ha valami nem működik

NINCS PANEL
Ellenőrizd a bekapcsolást, láthatóságot és pozíciórögzítést. Pozíció visszaállítása. A Saját feladatokhoz felismert encounter és saját alkalmas kiosztás is kell. A Teszt 5/10/25 megmutatja a kijelzőt.

NINCS JELZÉS / KÉRÉS
DBM-Core, azonos addonverzió, valódi raid/instance/encounter, vezetői jog, friss kiosztásszinkron, kizárás, spellismeret, CD és célpontadat ellenőrzése. Szürke és ? nem kész állapot. A saját kijelző nem küld kéréseket.

ISMERETLEN CÉLPONT
A dinamikus címzett az encounter célpontadatából jelenik meg. Addig Célpont még nem ismert felirat és szürke ikon látszik. Harcban újonnan ismert vagy változó címzett csak kijelzés marad harc végéig; addig actionbarról castolj. A soron keresztül a régi címzettre nem lehet castolni.

ALACSONY FPS
Jó átlagos FPS mellett is lehetnek rövid Lua/UI-akadások. Az MRC külön ciklusokra osztja a háttérben frissülő paneleket; a lejárati call és countdown gyors frissítése megmarad. A harci tervszinkron csak az elküldött kiosztásmezőket másolja; a teljes bizonyíték az eredeti feladaton marad. Ugyanannak a defensive állapotnak a várakozó jelentései egy friss jelentéssé olvadnak. /mrc perf indítja az opcionális helyi mérést. 30-60 mp raid combat után ismét /mrc perf: leállítás és darabszám/összes/maximális Lua-idő az MRC képkocka-, combat log-, addonüzenet- és panelkezelőire. A >=5ms darabszám hosszabb MRC-futásokat jelez. Frame gap: a teljes kliensképkocka ideje, más addonokkal és rendereléssel együtt; külön az MRC Lua-idejétől. Queue peak: a kimenő MRC-sor legnagyobb hossza. Ezekből a szerver- vagy hálózati késés nem azonosítható. Nem kapcsol globális script profilingot, nem küld raidüzenetet és nem ment adatot. Login/reload után kikapcsolt. Azonos encounterben/nézetben, zárt konfigurációval hasonlíts; ha marad az akadás, a kimenet segít a következő vizsgálatban.

A Diagnosztika / pullnapló valódi pull hibakeresésére való. Normál raidterv létrehozásához/megosztásához nem kell. Hibával, bossnévvel, raidmérettel és reprodukciós lépésekkel együtt exportáld.
