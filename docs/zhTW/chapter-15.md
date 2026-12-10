# 事先提出的邀請和被動小組

序言
透過配置的迷你對映動作,在工具欄上直接開啟Premade / Raid planner或AutoInvite. PallyPower 單獨開啟 /mrc pp 及其工具欄圖示;其移動按鈕使用專用 ElvUI 移動器。 視覺計劃從工具欄開啟; 沒有 EC 視覺計劃頁。 請選擇“ Raid- helper” 註冊 MaIN, 然後選擇其中之一 。 GRM 。單擊名冊行編輯字元、構建、專業化、協助和主坦克。/GLS 屬於所帶字元/build;缺失和部分資料仍然被標記。 GRM 僅讀取。
儲存不邀請。 在邀請開始時明確啟動預儲存。 線上選中字元佇列; 離線選擇等待準確字元。 其它選項從不自動替換 。 編輯/saving 在邀請時不替換執行中的快照。停止停止未來的邀請;重新裝入時絕不重灌。
計劃組成與Premade一起保持開放,包括離線選擇,絕不改變現場組成。將名冊成員拖入精確的組位;將全部位置互換給兩個參與者。EC Premade包括30個可編輯的組位。 WotLK 庫存模板和用於突襲的單獨編輯器/capacity/difficulty/strategy/Tank/Healer 輸入整個坦克/Healer 在文字框中計數,然後按 Enter 或儲存。 EC瀏覽、 儲存和複製不應用模板或更改預設; 設定為預設影響新計劃。 在預設計劃中, 選擇一個模板立即應用其突襲、 容量和作用目標。 摘要和組合將更新放在一起。 重新應用可抓取後文庫編輯。 如果成員或他們的位置不適合, 則拒絕較小的能力; 無人被刪除。 股票編輯和刪除持續進行 ; WotLK 在不覆蓋現有編輯的情況下恢復新增所缺少的股票。 刪除模板保留了已儲存的突襲計劃。 難度是一個規劃目標, 而不是自動遊戲設定 。 OS 達克和 奧杜亞 硬模式是策略,人才/pet- 依賴能力可能仍然不明。
邀 請
微聲幫助: ?help invite。幫助永遠不要啟動自動Invite。保留了的低聲命令單詞不能成為邀請密碼。自定義單詞是私人的,除非明確釋出給符合條件的傳送者。
聊天自動邀請是一個單獨的會話開關, 帶有 Guild/Whisper,發件人類別/ranks 和大小限制。一個密碼(預設 +),大小寫敏感,匹配為整個信件;沒有額外的命令單詞或本地允許/deny 列表中。原生忽略被尊重。AutoInvite、Buff Watch和Minimap有獨立的EC頁面。Solo在轉換為突襲前等待第一個被接受的成員。所有源都共享一個被限制的佇列。缺少成員邀請儲存已有的組。Disband/reinvite 需要預覽和明確確認; 停止不能撤消已完成的清除。 Loot/difficulty 未更改。
西班牙語
啟用治療器 Mana 和 戰鬥 時間用在自己的EC頁面上。 ElvUI 移動器和透明背景。 治療 Mana 顯示一個名稱/percentage 每名醫護人員一行,黃色/red 閾值是滑動( 預設為65%/ 30%); 紅色保持在黃色以下。 區域性警告預設只戰鬥: 黃色是靜態的, 紅色使用 DBM 1; 每個關卡都有一個開關, 聲音選擇和本地測試。 一個關卡警告一次, 在恢復的3個百分點後再加武裝。 關鍵是先到的; 幾個治療者可能共享一個警告。 樣本是靜默的, 但明確的測試除外。 面板不掃描 buffs 或計算支援任務。 列、 生長、 尺度、 大小和間隔仍然可以配置 。 戰鬥 時間測量實際戰鬥,而不是拉/Break 倒計時;它也與任務自動化關閉有關。

# DKP, invitations, DBM and Cell

`?help dkp` describes your net/gross balance and DKP-bank. `?dkp` reads your balance; `?dkp CharacterName` reads another character. The machine-readable balance response is retained. `?help dkp link` and `?help dkp requests` explain `?dkp link MainName`: a bank-link request, separate from GRM main/alt. It neither merges balances nor approves itself. Pending waits for approval; writing waits for native Officer Note acknowledgement. Rights, identity and financial work are revalidated. Wait five seconds between DKP requests.

`?help invite`, `?help invite conditions` and `?help invite states` explain MRC AutoInvite. The organizer starts it explicitly. Send the exact word; the default is `+`. A custom word is private unless explicitly shared with eligible requesters. Enabled channel, guild rank/friends/audience, level, selected Premade character, native invite rights, combat, existing membership and free raid places remain authoritative. Help starts nothing. A sent invitation is not joined membership. Stopping cancels unsent work and does not replay it later.

`?help dbm` describes the native `status` whisper during an active boss fight. DBM owns AutoRespond, safe-sender checks and the raid leader's status-whisper restriction. Helper does not invoke or replace DBM's responder.

`?help cell` lists the receiver's current Spell Request keyword patterns; `?help cell conditions` explains the conditions. Patterns are case-insensitive Lua patterns. Cell may require a known Spell, free Cooldown, missing Buff and a visible group unit. A request indicator or Cooldown reply is not a cast confirmation; no automatic cast is performed. Queued help is invalidated if keywords or relevant settings change.

## Main Tank and DKP loot settings

A plan may contain several Tanks and at most one Main Tank. Invitations and reinvites never call protected MT assignment directly. Outside combat, click Apply native Main Tank in AutoInvite. The action clears previous native MT flags and applies the plan's one MT; a plan without MT clears the flags only. The click waits for actual native raid confirmation. Combat, stopping, authority loss or a changed recipient invalidates a prepared action.

The effective LM follows the DKP context for the same raid, size and guild/realm while preserving the saved plan's own LM flag. DKP owns native loot method and threshold; Premade never forces Master Loot. An absent provider or unsuitable profile is reported separately. Group placement, MT, loot and leader handover have independent outcomes. Waiting for loot does not block placement or leader handover. The new leader must start their own invitation session explicitly.
