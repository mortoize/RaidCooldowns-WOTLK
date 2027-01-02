# RaidCooldowns-WOTLK

> A 0.1.19-RC8 tesztverzió dokumentációja. A Ready, a Magic és a Buff Watch egy frissítés alatt újra felhasználja az Amplify Magic és a Dampen Magic már lekért nevét. A Buffokat továbbra is célpontonként ellenőrzi. Kevesebb ismételt ellenőrzés szükséges a harci napló és a csoportlista feldolgozásához. A Buff Watch saját frissítésén belül csak a lejárati időt tárolja. A Ready és a Magic panel kevesebb művelettel ellenőrzi a Buffokat. A Buff Watch az adott frissítésen belül a visszaszámláláshoz is felhasználja a használhatósági vizsgálat eredményét. A Buff Watch harc közben bejegyzésenként egyszer választ Sealt, és csak szükség esetén változtatja a darabszám láthatóságát. A Buff Watch csak a végleges időt és darabszámot írja ki. A Buff Watch egy panel frissítésén belül újra felhasználja a már feloldott Spell-neveket és a játékos nevét. A következő frissítéskor újra lekéri őket.

A Lua Lab külön méri a Ready Buffs, Buff Watch és Mage panelek olvasásait, a már meglévő újrafelhasználást és a harci napló feldolgozását. A mérés csak külön indítás után aktív. A döntések és az alapbeállítások változatlanok.

ElvUI → Raid Cooldowns → Mage / Hunter. A raidvezető bossonként és nehézségenként jelölheti ki a Mage-buffokat és a Hunterek sorrendjét. Saurfangnál az Amplify Magic az alapérték. A Dampen Magic a gyógyítást is csökkenti, ezért külön választható. Valithriánál előbb ellenőrizd a célzást az adott realmen. A Tranquilizing Shot jelzése után kézzel lőj a megjelölt célpontra.

Original WoW 3.3.5a / build 12340 / Interface 30300 / Lua 5.1. Verzió: 0.1.19-RC8.

<!-- installer-download:start -->
**Telepíthető RC ZIP** [RaidCooldowns-WOTLK-0.1.19-RC8.zip](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/download/v0.1.19-RC8/RaidCooldowns-WOTLK-0.1.19-RC8.zip)

[Kiadási leírás és SHA256-ellenőrzőösszeg](https://github.com/mortoize/RaidCooldowns-WOTLK/releases/tag/v0.1.19-RC8)
<!-- installer-download:end -->


A Releases oldal telepítő ZIP-jének addonmappáit másold az Interface/AddOns alá, teljesen bezárt játék mellett. A WTF/SavedVariables megmarad. A Source és Development könyvtár fejlesztői forrás, nem telepítési burkolómappa.

A kötelező és opcionális függések külön szerepelnek a TOC-kban. Az offline CI nem natív render-, combat- vagy FPS-igazolás. Részletek: [README](../README.md), [tesztek](../TESTING.md), [licencek](../THIRD_PARTY_NOTICES.md).

## Fejlesztés támogatása

Ha hasznosak az addonok, a fejlesztést a [Buy Me a Coffee](https://buymeacoffee.com/mortoize) oldalon támogathatod. Köszönöm! A támogatás önkéntes.
