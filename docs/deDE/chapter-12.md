# 8. Fehlerbehebung

KEIN PANEL
Überprüfen Sie Enabled, Sichtbarkeit und Positionssperre. Verwenden Sie die Position zurücksetzen. Meine aufgaben erfordern eine anerkannte begegnung und berechtigte persönliche einsätze. Verwenden Sie Test 5/10/25, um das Display zu überprüfen.

KEINE WARNUNG / KEINE ANTRAGKONTROLLE DBMKern, passende Addon-Versionen, echter Raid/instance/encounter Kontext, Führungsautorität, aktuelle Politiksynchronisation, Ausschlüsse, Rechtschreibkenntnisse, Bereitschaft und Zielbeweise. Grau und ? sind nicht bereit. Die persönliche Anzeige sendet keine Anfragen.

UNKANNTES ZIEL
Dynamische Empfänger erscheinen, wenn die Begegnung identifizierende Beweise liefert. Bis dahin sagt das Display Target noch nicht bekannt und bleibt grau. Ein Empfänger, der zuerst während des Kampfes identifiziert oder geändert wurde, bleibt nur für die Ansicht, bis er nach dem Kampf vorbereitet ist; Verwenden Sie Ihre Aktionsleiste in der Zwischenzeit. Der alte Empfänger kann nicht durch diese Zeile geworfen werden.

Niedrige FPS
Gute durchschnittliche FPS kann noch kurze Lua/UI Stände verstecken. MRC verteilt die Arbeit im Hintergrundpanel über Ticks; Terminanrufe und Countdowns behalten ihre schnellen Updates. Kampf Snapshots kopieren nur übertragene Zuordnungsfelder; der vollständige Beweis bleibt bei den ursprünglichen Aufgaben. Wiederholte Warteschlangen-Defensivberichte werden zu einem neuen Bericht pro Slot zusammengefasst. /mrc perf startet eine optionale lokale Messung. Führen Sie es nach 30-60 Sekunden Raid-Kampf erneut aus, um die Anzahl der Bilder zu stoppen und zu drucken, die gesamte und maximale Lua-Zeit für Frames, Kampfprotokollereignisse, Addon-Nachrichten und Panels. A >=5ms kennzeichnet längere MRC-Handlerläufe. Frame-Lücke zeigt das gesamte Client-Frame-Intervall (einschließlich anderer Addons/rendering), getrennt von der MRC Lua-Zeit; Warteschlangenspitze zeigt den ausgehenden MRC-Backlog. Diese Zähler identifizieren die Latenz von server/network nicht. Es ermöglicht kein globales Skriptprofiling, sendet keine Raid-Nachrichten oder speichert Daten. Es ist ausgeschaltet nach login/reload. Vergleichen Sie die gleiche Begegnung/view mit geschlossener Konfiguration und melden Sie die Ausgabe, wenn das Stottern erhalten bleibt.

Diagnostik / Pull-Protokoll ist für die Untersuchung der tatsächlichen Pulls. Es ist nicht erforderlich, den gewöhnlichen Raid-Plan zu erstellen oder zu verteilen. Exportieren Sie es mit den Schritten Fehler, Chef, Raidgröße und Reproduktion.
