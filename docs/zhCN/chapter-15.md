# 事先提出的邀请和被动小组

序言
通过配置的迷你映射动作,在工具栏上直接打开Premade / Raid planner或AutoInvite. PallyPower 单独打开 /mrc pp 及其工具栏图标;其移动按钮使用专用 ElvUI 移动器。 视觉计划从工具栏打开; 没有 EC 视觉计划页。 请选择“ Raid- helper” 注册 MaIN, 然后选择其中之一 。 GRM 。单击名册行编辑字符、构建、专业化、协助和主坦克。/GLS 属于所带字符/build;缺失和部分数据仍然被标记。 GRM 仅读取。
保存不邀请。 在邀请开始时明确启动预保存。 在线选中字符队列; 离线选择等待准确字符。 其它选项从不自动替换 。 编辑/saving 在邀请时不替换运行中的快照。停止停止未来的邀请;重新装入时绝不重装。
计划组成与Premade一起保持开放,包括离线选择,绝不改变现场组成。将名册成员拖入精确的组位;将全部位置互换给两个参与者。EC Premade包括30个可编辑的组位。 WotLK 库存模板和用于突袭的单独编辑器/capacity/difficulty/strategy/Tank/Healer 输入整个坦克/Healer 在文本框中计数,然后按 Enter 或保存。 EC浏览、 保存和复制不应用模板或更改默认; 设置为默认影响新计划。 在预设计划中, 选择一个模板立即应用其突袭、 容量和作用目标。 摘要和组合将更新放在一起。 重新应用可抓取后文库编辑。 如果成员或他们的位置不适合, 则拒绝较小的能力; 无人被删除。 股票编辑和删除持续进行 ; WotLK 在不覆盖现有编辑的情况下恢复添加所缺少的股票。 删除模板保留了已保存的突袭计划。 难度是一个规划目标, 而不是自动游戏设置 。 OS 达克和 奥杜尔 硬模式是策略,人才/pet- 依赖能力可能仍然不明。
邀 请
微声帮助: ?help invite。帮助永远不要启动自动Invite。保留了的低声命令单词不能成为邀请密码。自定义单词是私人的,除非明确发布给符合条件的发送者。
聊天自动邀请是一个单独的会话开关, 带有 Guild/Whisper,发件人类别/ranks 和大小限制。一个密码(默认 +),大小写敏感,匹配为整个信件;没有额外的命令单词或本地允许/deny 列表中。原生忽略被尊重。AutoInvite、Buff Watch和Minimap有独立的EC页面。Solo在转换为突袭前等待第一个被接受的成员。所有源都共享一个被限制的队列。缺少成员邀请保存已有的组。Disband/reinvite 需要预览和明确确认; 停止不能撤消已完成的清除。 Loot/difficulty 未更改。
西班牙语
启用治疗器 Mana 和 战斗 时间用在自己的EC页面上。 ElvUI 移动器和透明背景。 治疗 Mana 显示一个名称/percentage 每名医护人员一行,黄色/red 阈值是滑动( 默认为65%/ 30%); 红色保持在黄色以下。 局部警告默认只战斗: 黄色是静态的, 红色使用 DBM 1; 每个关卡都有一个开关, 声音选择和本地测试。 一个关卡警告一次, 在恢复的3个百分点后再加武装。 关键是先到的; 几个治疗者可能共享一个警告。 样本是静默的, 但明确的测试除外。 面板不扫描 buffs 或计算支持任务。 列、 生长、 尺度、 大小和间隔仍然可以配置 。 战斗 时间测量实际战斗,而不是拉/Break 倒计时;它也与任务自动化关闭有关。

# DKP, invitations, DBM and Cell

`?help dkp` describes your net/gross balance and DKP-bank. `?dkp` reads your balance; `?dkp CharacterName` reads another character. The machine-readable balance response is retained. `?help dkp link` and `?help dkp requests` explain `?dkp link MainName`: a bank-link request, separate from GRM main/alt. It neither merges balances nor approves itself. Pending waits for approval; writing waits for native Officer Note acknowledgement. Rights, identity and financial work are revalidated. Wait five seconds between DKP requests.

`?help invite`, `?help invite conditions` and `?help invite states` explain MRC AutoInvite. The organizer starts it explicitly. Send the exact word; the default is `+`. A custom word is private unless explicitly shared with eligible requesters. Enabled channel, guild rank/friends/audience, level, selected Premade character, native invite rights, combat, existing membership and free raid places remain authoritative. Help starts nothing. A sent invitation is not joined membership. Stopping cancels unsent work and does not replay it later.

`?help dbm` describes the native `status` whisper during an active boss fight. DBM owns AutoRespond, safe-sender checks and the raid leader's status-whisper restriction. Helper does not invoke or replace DBM's responder.

`?help cell` lists the receiver's current Spell Request keyword patterns; `?help cell conditions` explains the conditions. Patterns are case-insensitive Lua patterns. Cell may require a known Spell, free Cooldown, missing Buff and a visible group unit. A request indicator or Cooldown reply is not a cast confirmation; no automatic cast is performed. Queued help is invalidated if keywords or relevant settings change.

## Main Tank and DKP loot settings

A plan may contain several Tanks and at most one Main Tank. Invitations and reinvites never call protected MT assignment directly. Outside combat, click Apply native Main Tank in AutoInvite. The action clears previous native MT flags and applies the plan's one MT; a plan without MT clears the flags only. The click waits for actual native raid confirmation. Combat, stopping, authority loss or a changed recipient invalidates a prepared action.

The effective LM follows the DKP context for the same raid, size and guild/realm while preserving the saved plan's own LM flag. DKP owns native loot method and threshold; Premade never forces Master Loot. An absent provider or unsuitable profile is reported separately. Group placement, MT, loot and leader handover have independent outcomes. Waiting for loot does not block placement or leader handover. The new leader must start their own invitation session explicitly.
