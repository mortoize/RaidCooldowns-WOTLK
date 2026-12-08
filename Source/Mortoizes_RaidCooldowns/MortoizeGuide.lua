-- Generated help index. Body strings are in the optional documentation addon.
local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"]
L.guide={order={"installation","chapter-1","chapter-2","chapter-3","chapter-4","chapter-5","chapter-6","chapter-7","chapter-8","chapter-9","chapter-10","chapter-11","chapter-12","chapter-13","chapter-14","chapter-15","localization"},locales={}}
L.guideDataAddon="Mortoizes_RaidCooldowns_Documentation"
L.guideState="not-ready"
function L:EnsureGuide()
 if self.guideDataReady then self.guideState="ready";return true end
 if self.guideState=="loading"or self.guideState=="error"then return false end
 if InCombatLockdown and InCombatLockdown()then return false end
 self.guideState="loading"
 local ok,reason
 if LoadAddOn then
  local success,value,err=pcall(LoadAddOn,self.guideDataAddon)
  ok=success and value;reason=success and err or value
 end
 if ok and self.guideDataReady then self.guideState="ready";self.guideError=nil;return true end
 self.guideState="error";self.guideError=tostring(reason or"MISSING");return false
end
local function page(code,id,title)
 return setmetatable({title=title},{__index=function(t,key)
  if key~="text"then return end
  if not L:EnsureGuide()then
   return (L.TextID and L:TextID("HELP")or"Help")..": "..L.guideDataAddon.." ("..tostring(L.guideError or"combat")..")"
  end
  local selected=L.guideBodies[code]or{}
  local value=selected[id]or(L.guideBodies.enUS or{})[id]or""
  rawset(t,"text",value);return value
 end})
end
L.guide.locales["enUS"]={
 ["installation"]=page("enUS","installation","Installation and updates"),
 ["chapter-1"]=page("enUS","chapter-1","Mana rotation / LK opening"),
 ["chapter-2"]=page("enUS","chapter-2","Raid tools, Buff Watch and Visual Plan"),
 ["chapter-3"]=page("enUS","chapter-3","Single-client raid operation"),
 ["chapter-4"]=page("enUS","chapter-4","Observer, boss selection and panel tests"),
 ["chapter-5"]=page("enUS","chapter-5","1. Start here"),
 ["chapter-6"]=page("enUS","chapter-6","2. Assignments and shouts"),
 ["chapter-7"]=page("enUS","chapter-7","3. My assignments"),
 ["chapter-8"]=page("enUS","chapter-8","4. Leader command panel"),
 ["chapter-9"]=page("enUS","chapter-9","5. Targets, cooldowns and mana"),
 ["chapter-10"]=page("enUS","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("enUS","chapter-11","7. Samples and DBM test"),
 ["chapter-12"]=page("enUS","chapter-12","8. Troubleshooting"),
 ["chapter-13"]=page("enUS","chapter-13","9. Buff panel and expiry"),
 ["chapter-14"]=page("enUS","chapter-14","10. Resurrection, mana and review"),
 ["chapter-15"]=page("enUS","chapter-15","Premade, invitations and passive panels"),
 ["localization"]=page("enUS","localization","Languages and the EC guide"),
}
L.guide.locales["huHU"]={
 ["installation"]=page("huHU","installation","Telepítés és frissítés"),
 ["chapter-1"]=page("huHU","chapter-1","Manakör / LK első átmenet"),
 ["chapter-2"]=page("huHU","chapter-2","Raid tools, Buff Watch és Visual Plan"),
 ["chapter-3"]=page("huHU","chapter-3","Egyklienses raid működés"),
 ["chapter-4"]=page("huHU","chapter-4","Megfigyelő, bossválasztás és panelteszt"),
 ["chapter-5"]=page("huHU","chapter-5","1. Kezdd itt"),
 ["chapter-6"]=page("huHU","chapter-6","2. Kiosztás és shoutok"),
 ["chapter-7"]=page("huHU","chapter-7","3. Saját feladatok"),
 ["chapter-8"]=page("huHU","chapter-8","4. Vezetői vezérlőpanel"),
 ["chapter-9"]=page("huHU","chapter-9","5. Célpont, CD és mana"),
 ["chapter-10"]=page("huHU","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("huHU","chapter-11","7. Minták és DBM-teszt"),
 ["chapter-12"]=page("huHU","chapter-12","8. Ha valami nem működik"),
 ["chapter-13"]=page("huHU","chapter-13","9. Buffpanel és lejárat"),
 ["chapter-14"]=page("huHU","chapter-14","10. Feltámasztás, mana és értékelés"),
 ["chapter-15"]=page("huHU","chapter-15","Premade, meghívások és figyelőpanelek"),
 ["localization"]=page("huHU","localization","Nyelvek és az EC súgó"),
}
L.guide.locales["deDE"]={
 ["installation"]=page("deDE","installation","Installation und Aktualisierungen"),
 ["chapter-1"]=page("deDE","chapter-1","Mana-Rotation / LK Öffnung"),
 ["chapter-2"]=page("deDE","chapter-2","Raid-Tools, Buff Watch und Visual Plan"),
 ["chapter-3"]=page("deDE","chapter-3","Ein-Client-Raid-Operation"),
 ["chapter-4"]=page("deDE","chapter-4","Beobachter, Chefauswahl und Panel-Tests"),
 ["chapter-5"]=page("deDE","chapter-5","1. Beginnen Sie hier"),
 ["chapter-6"]=page("deDE","chapter-6","2. Aufgaben und Rufe"),
 ["chapter-7"]=page("deDE","chapter-7","3. Meine Aufgaben"),
 ["chapter-8"]=page("deDE","chapter-8","4. Befehlshaber des Führers"),
 ["chapter-9"]=page("deDE","chapter-9","5. Ziele, Cooldowns und Mana"),
 ["chapter-10"]=page("deDE","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("deDE","chapter-11","7. Proben und DBM-Test"),
 ["chapter-12"]=page("deDE","chapter-12","8. Fehlerbehebung"),
 ["chapter-13"]=page("deDE","chapter-13","9. Buff-Panel und Ablauf"),
 ["chapter-14"]=page("deDE","chapter-14","10. Auferstehung, Mana und Review"),
 ["chapter-15"]=page("deDE","chapter-15","Premade, Einladungen und passive Panels"),
 ["localization"]=page("deDE","localization","Sprachen und der EG-Leitfaden"),
}
L.guide.locales["frFR"]={
 ["installation"]=page("frFR","installation","Installation et mises à jour"),
 ["chapter-1"]=page("frFR","chapter-1","Rotation Mana / Ouverture LK"),
 ["chapter-2"]=page("frFR","chapter-2","Outils de raid, montre de buff et plan visuel"),
 ["chapter-3"]=page("frFR","chapter-3","Opération de raid à un seul client"),
 ["chapter-4"]=page("frFR","chapter-4","Tests d'observateur, de sélection des chefs et de jury"),
 ["chapter-5"]=page("frFR","chapter-5","1.  Commencez ici."),
 ["chapter-6"]=page("frFR","chapter-6","2. Attributions et cris"),
 ["chapter-7"]=page("frFR","chapter-7","3.  Mes devoirs"),
 ["chapter-8"]=page("frFR","chapter-8","4.  Panneau de commande Leader"),
 ["chapter-9"]=page("frFR","chapter-9","5. Cibles, refroidissements et mana"),
 ["chapter-10"]=page("frFR","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("frFR","chapter-11","7.  Échantillons et essai DBM"),
 ["chapter-12"]=page("frFR","chapter-12","8. Dépannage"),
 ["chapter-13"]=page("frFR","chapter-13","9.  Panneau de buffle et expiration"),
 ["chapter-14"]=page("frFR","chapter-14","10. Résurrection, mana et révision"),
 ["chapter-15"]=page("frFR","chapter-15","Préfabriqués, invitations et panneaux passifs"),
 ["localization"]=page("frFR","localization","Les langues et le guide de la CE"),
}
L.guide.locales["esES"]={
 ["installation"]=page("esES","installation","Instalación y actualizaciones"),
 ["chapter-1"]=page("esES","chapter-1","Rotación Mana / Apertura LK"),
 ["chapter-2"]=page("esES","chapter-2","Herramientas de raid, Buff Watch y Plan Visual"),
 ["chapter-3"]=page("esES","chapter-3","Operación de redada de un solo cliente"),
 ["chapter-4"]=page("esES","chapter-4","Observador, selección jefe y pruebas de panel"),
 ["chapter-5"]=page("esES","chapter-5","1. Empieza aquí."),
 ["chapter-6"]=page("esES","chapter-6","2. Asignaciones y gritos"),
 ["chapter-7"]=page("esES","chapter-7","3. Mis asignaciones"),
 ["chapter-8"]=page("esES","chapter-8","4. Panel de mando"),
 ["chapter-9"]=page("esES","chapter-9","5. Metas, refrescos y maná"),
 ["chapter-10"]=page("esES","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("esES","chapter-11","7. Muestras y prueba DBM"),
 ["chapter-12"]=page("esES","chapter-12","8. Solución de problemas"),
 ["chapter-13"]=page("esES","chapter-13","9. Buff panel y caducidad"),
 ["chapter-14"]=page("esES","chapter-14","10. Resurrección, maná y revisión"),
 ["chapter-15"]=page("esES","chapter-15","Prehecho, invitaciones y paneles pasivos"),
 ["localization"]=page("esES","localization","Idiomas y guía de la CE"),
}
L.guide.locales["esMX"]={
 ["installation"]=page("esMX","installation","Instalación y actualizaciones"),
 ["chapter-1"]=page("esMX","chapter-1","Rotación Mana / Apertura LK"),
 ["chapter-2"]=page("esMX","chapter-2","Herramientas de raid, Buff Watch y Plan Visual"),
 ["chapter-3"]=page("esMX","chapter-3","Operación de redada de un solo cliente"),
 ["chapter-4"]=page("esMX","chapter-4","Observador, selección jefe y pruebas de panel"),
 ["chapter-5"]=page("esMX","chapter-5","1. Empieza aquí."),
 ["chapter-6"]=page("esMX","chapter-6","2. Asignaciones y gritos"),
 ["chapter-7"]=page("esMX","chapter-7","3. Mis asignaciones"),
 ["chapter-8"]=page("esMX","chapter-8","4. Panel de mando"),
 ["chapter-9"]=page("esMX","chapter-9","5. Metas, refrescos y maná"),
 ["chapter-10"]=page("esMX","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("esMX","chapter-11","7. Muestras y prueba DBM"),
 ["chapter-12"]=page("esMX","chapter-12","8. Solución de problemas"),
 ["chapter-13"]=page("esMX","chapter-13","9. Buff panel y caducidad"),
 ["chapter-14"]=page("esMX","chapter-14","10. Resurrección, maná y revisión"),
 ["chapter-15"]=page("esMX","chapter-15","Prehecho, invitaciones y paneles pasivos"),
 ["localization"]=page("esMX","localization","Idiomas y guía de la CE"),
}
L.guide.locales["ruRU"]={
 ["installation"]=page("ruRU","installation","Установка и обновления"),
 ["chapter-1"]=page("ruRU","chapter-1","Мана вращение / LK открытие"),
 ["chapter-2"]=page("ruRU","chapter-2","Рейд-инструменты, Buff Watch и Visual Plan"),
 ["chapter-3"]=page("ruRU","chapter-3","Одноклиентская рейдовая операция"),
 ["chapter-4"]=page("ruRU","chapter-4","Наблюдатель, выбор босса и панельные тесты"),
 ["chapter-5"]=page("ruRU","chapter-5","1. Начните здесь"),
 ["chapter-6"]=page("ruRU","chapter-6","2. Задания и крики"),
 ["chapter-7"]=page("ruRU","chapter-7","3. Мои задания"),
 ["chapter-8"]=page("ruRU","chapter-8","4. Руководитель командной группы"),
 ["chapter-9"]=page("ruRU","chapter-9","5. Цели, охлаждения и мана"),
 ["chapter-10"]=page("ruRU","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("ruRU","chapter-11","7. Образцы и тест DBM"),
 ["chapter-12"]=page("ruRU","chapter-12","8. устранение неполадок"),
 ["chapter-13"]=page("ruRU","chapter-13","9. Бафф-панель и срок годности"),
 ["chapter-14"]=page("ruRU","chapter-14","10. Воскресение, мана и обзор"),
 ["chapter-15"]=page("ruRU","chapter-15","Предварительные, приглашения и пассивные панели"),
 ["localization"]=page("ruRU","localization","Языки и руководство ЕС"),
}
L.guide.locales["koKR"]={
 ["installation"]=page("koKR","installation","설치 및 업데이트"),
 ["chapter-1"]=page("koKR","chapter-1","Mana 교체/LK 오프닝"),
 ["chapter-2"]=page("koKR","chapter-2","Raid 도구, 버프 시계 및 비주얼 계획"),
 ["chapter-3"]=page("koKR","chapter-3","단일 클라이언트 레이드 작업"),
 ["chapter-4"]=page("koKR","chapter-4","관찰자, 보스 선택 및 패널 테스트"),
 ["chapter-5"]=page("koKR","chapter-5","1. 이태리"),
 ["chapter-6"]=page("koKR","chapter-6","2. 할당 및 외침"),
 ["chapter-7"]=page("koKR","chapter-7","3. 내 할당"),
 ["chapter-8"]=page("koKR","chapter-8","4. 리더 명령 패널"),
 ["chapter-9"]=page("koKR","chapter-9","5. 대상, 재사용 대기시간 및 마나"),
 ["chapter-10"]=page("koKR","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("koKR","chapter-11","7. 표본과 DBM 시험"),
 ["chapter-12"]=page("koKR","chapter-12","8. 관련 상품"),
 ["chapter-13"]=page("koKR","chapter-13","9. 버프 패널과 expiry"),
 ["chapter-14"]=page("koKR","chapter-14","10. Resurrection, 마나 및 리뷰"),
 ["chapter-15"]=page("koKR","chapter-15","Premade, 초대 및 수동 패널"),
 ["localization"]=page("koKR","localization","언어 및 EC 가이드"),
}
L.guide.locales["zhCN"]={
 ["installation"]=page("zhCN","installation","安装和更新"),
 ["chapter-1"]=page("zhCN","chapter-1","玛娜旋转/ LK 打开"),
 ["chapter-2"]=page("zhCN","chapter-2","突击工具、巴夫观察和视觉计划"),
 ["chapter-3"]=page("zhCN","chapter-3","单一客户突袭行动"),
 ["chapter-4"]=page("zhCN","chapter-4","观察员、上司甄选和小组测试"),
 ["chapter-5"]=page("zhCN","chapter-5","1.  从这里开始"),
 ["chapter-6"]=page("zhCN","chapter-6","2. 任务和喊叫声"),
 ["chapter-7"]=page("zhCN","chapter-7","3.  我的任务"),
 ["chapter-8"]=page("zhCN","chapter-8","4. 领导指挥小组"),
 ["chapter-9"]=page("zhCN","chapter-9","5. 目标、冷却和mana"),
 ["chapter-10"]=page("zhCN","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("zhCN","chapter-11","7. 样本和 DBM 测试"),
 ["chapter-12"]=page("zhCN","chapter-12","8. 解决问题"),
 ["chapter-13"]=page("zhCN","chapter-13","9. Buff 面板和过期"),
 ["chapter-14"]=page("zhCN","chapter-14","10. 复活、曼纳和复议"),
 ["chapter-15"]=page("zhCN","chapter-15","事先提出的邀请和被动小组"),
 ["localization"]=page("zhCN","localization","语文和欧共体指南"),
}
L.guide.locales["zhTW"]={
 ["installation"]=page("zhTW","installation","安裝和更新"),
 ["chapter-1"]=page("zhTW","chapter-1","瑪娜旋轉/ LK 開啟"),
 ["chapter-2"]=page("zhTW","chapter-2","突擊工具、巴夫觀察和視覺計劃"),
 ["chapter-3"]=page("zhTW","chapter-3","單一客戶突襲行動"),
 ["chapter-4"]=page("zhTW","chapter-4","觀察員、上司甄選和小組測試"),
 ["chapter-5"]=page("zhTW","chapter-5","1.  從這裡開始"),
 ["chapter-6"]=page("zhTW","chapter-6","2. 任務和喊叫聲"),
 ["chapter-7"]=page("zhTW","chapter-7","3.  我的任務"),
 ["chapter-8"]=page("zhTW","chapter-8","4. 領導指揮小組"),
 ["chapter-9"]=page("zhTW","chapter-9","5. 目標、冷卻和mana"),
 ["chapter-10"]=page("zhTW","chapter-10","6. PallyPower"),
 ["chapter-11"]=page("zhTW","chapter-11","7. 樣本和 DBM 測試"),
 ["chapter-12"]=page("zhTW","chapter-12","8. 解決問題"),
 ["chapter-13"]=page("zhTW","chapter-13","9. Buff 面板和過期"),
 ["chapter-14"]=page("zhTW","chapter-14","10. 復活、曼納和複議"),
 ["chapter-15"]=page("zhTW","chapter-15","事先提出的邀請和被動小組"),
 ["localization"]=page("zhTW","localization","語文和歐共體指南"),
}
