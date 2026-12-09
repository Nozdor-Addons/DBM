local mod	= DBM:NewMod("Manabonk", "DBM-SiegeOfDalaran", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(53080)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 87209 87219 87228 87235 87236",
	"SPELL_CAST_SUCCESS 87200 87201 87219 87228 87223 87225 87236",
	"SPELL_AURA_APPLIED 87200 87201 87206 87214 87242 87223",
	"SPELL_AURA_APPLIED_DOSE 87200",
	"SPELL_AURA_REMOVED 87206 87214 87242",
	"SPELL_DAMAGE 87205 87218 87221 87239",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_HEALTH"
)

--[[ Минигоб Манабонк (53080), Площадка Краса. Числа — boss_manabonk.cpp и
siege_of_dalaran_data.h; 10 об. и 25 об. по таймингам одинаковы.
Механики ставит общая очередь: одновременно идут не больше двух разных
(в 10 об. с 35% заслон, осколок и метки — строго по одной), откат — от
фактического запуска. Поэтому все таймеры — CD (минимум), повторы могут
сдвигаться на время чужих механик.

Пулл:
  Небесный осколок          12 с, затем 30 / 26 / 22 / 10 с (ф1 / ф2 / ф3 / Коллапс)
  Перегрузка маны (танк)    16 с, затем 18 с (только в ближнем бою, иначе +1 с)
  Нестабильная полиморфия   24 с, затем 42 с (2 / 5 целей, 12 с до казни)
  Резонирующая метка, танк  38 с, затем 38 с, весь бой (6 с до взрыва)
  Ледяной заслон            50 с, затем 45 с (каст 1,5 с; не ближе 22,5 с к прошлому)
  Берсерк                   546 с
75% и 40%: Коллапсирующая сфера. Способности ставятся на паузу с остатком,
  босс доигрывает начатые механики, бежит в центр, подготовка 3 с (87235),
  сфера 10 с (87236, притяжение), взрыв (87239) и Кольцевая волна
  (~4,2 с до ограждения, перепрыгнуть). После волны остатки возвращаются:
  первый не раньше 1,5 с, следующие через 2 с друг за другом.
65%: Нестабильность — Мана-бомба через 10 с, затем 34 с (1 / 2 бомбы);
  метка на случайных через 5 с, затем 30 с (1 / 2 цели).
35%: Абсолютный ноль, каст 5 с (87219); бомбы прекращаются; осколок не
  раньше 6 с после льда. Пройденный во время сферы — после ее волны.
10%: Коллапс тайной магии (87223): 60 с до вайпа; Ледяная волна каждые 6 с,
  Нарастающая мощь каждые 5 с; Перегрузка, полиморфия, заслон и бомбы
  прекращаются, метки продолжаются.
]]

local warnOverload			= mod:NewStackAnnounce(87200, 2, nil, "Tank|Healer")
local warnPolymorph			= mod:NewTargetNoFilterAnnounce(87206, 4)
local warnManaBomb			= mod:NewTargetNoFilterAnnounce(87214, 3)
local warnResonantMark		= mod:NewTargetNoFilterAnnounce(87242, 3)
local warnSphereSoon		= mod:NewSoonAnnounce(87236, 2)
local warnPhase2Soon		= mod:NewPrePhaseAnnounce(2, 1)
local warnPhase2			= mod:NewPhaseAnnounce(2, 2)
local warnPhase3Soon		= mod:NewPrePhaseAnnounce(3, 1)
local warnPhase3			= mod:NewPhaseAnnounce(3, 2)
local warnPhase4Soon		= mod:NewPrePhaseAnnounce(4, 1)
local warnPhase4			= mod:NewPhaseAnnounce(4, 2)

local specWarnOverloadStack	= mod:NewSpecialWarningStack(87200, nil, 3, nil, nil, 1, 6)
local specWarnOverloadTaunt	= mod:NewSpecialWarningTaunt(87200, nil, nil, nil, 1, 2)
local specWarnShard			= mod:NewSpecialWarningSoak(87201, nil, nil, nil, 2, 2)
local specWarnPolymorph		= mod:NewSpecialWarning("specWarnPolymorph", nil, nil, nil, 3, 2, nil, 87206)
local specWarnIceWall		= mod:NewSpecialWarning("specWarnIceWall", nil, nil, nil, 2, 2, nil, 87209)
local specWarnManaBomb		= mod:NewSpecialWarning("specWarnManaBomb", nil, nil, nil, 1, 2, nil, 87214)
local specWarnMarkYou		= mod:NewSpecialWarningMoveAway(87242, nil, nil, nil, 1, 2)
local specWarnOrbs			= mod:NewSpecialWarningDodge(87245, nil, nil, nil, 2, 2)
local specWarnSphere		= mod:NewSpecialWarningRun(87236, nil, nil, nil, 4, 2)
local specWarnWave			= mod:NewSpecialWarningJump(87270, nil, nil, nil, 2, 2)
local specWarnAbsoluteZero	= mod:NewSpecialWarning("specWarnAbsoluteZero", nil, nil, nil, 2, 2, nil, 87219)
local specWarnCollapse		= mod:NewSpecialWarningSpell(87223, nil, nil, nil, 2, 2)
local specWarnGTFO			= mod:NewSpecialWarningGTFO(87221, nil, nil, nil, 1, 8)

local yellManaBomb			= mod:NewYellMe(87214)
local yellResonantMark		= mod:NewYellMe(87242)

local timerOverloadCD		= mod:NewCDTimer(18, 87200, nil, "Tank|Healer", nil, 5)
local timerShardCD			= mod:NewCDTimer(30, 87201, nil, nil, nil, 3)
local timerShardFall		= mod:NewCastTimer(6, 87202, nil, nil, nil, 3)
local timerPolymorphCD		= mod:NewCDTimer(42, 87206, nil, nil, nil, 3)
local timerPolymorphYou		= mod:NewBuffFadesTimer(12, 87206, nil, nil, nil, 5)
local timerIceWallCD		= mod:NewCDTimer(45, 87209, nil, nil, nil, 1)
local timerManaBombCD		= mod:NewCDTimer(34, 87214, nil, nil, nil, 3)
local timerManaBombYou		= mod:NewBuffFadesTimer(10, 87214, nil, nil, nil, 5)
local timerResonantCD		= mod:NewCDTimer(30, 87242, nil, nil, nil, 3)
local timerTankMarkCD		= mod:NewTimer(38, "TimerTankMark", 87242, nil, nil, 5)
local timerResonantExplode	= mod:NewTargetTimer(6, 87242, nil, nil, nil, 3)
local timerSpherePrecast	= mod:NewCastTimer(3, 87235, nil, nil, nil, 2)
local timerSpherePull		= mod:NewCastTimer(10, 87236, nil, nil, nil, 2)
local timerAbsoluteZero		= mod:NewCastTimer(5, 87219, nil, nil, nil, 2)
local timerFrostWave		= mod:NewNextTimer(6, 87225, nil, "Healer", nil, 2)
local timerCollapse			= mod:NewTimer(60, "TimerCollapse", 87226, nil, nil, 2)

local berserkTimer			= mod:NewBerserkTimer(546)

local GetTime, UnitHealth, UnitHealthMax = GetTime, UnitHealth, UnitHealthMax
local tsort, wipe, mmax = table.sort, table.wipe, math.max

-- Откат осколка по фазе в момент запуска (ShardCooldown).
local shardCD = { 30, 26, 22, 10 }
-- Таймеры, которые ядро ставит на паузу на время сферы (AbilityEvents).
local abilityTimers = {
	timerOverloadCD, timerShardCD, timerPolymorphCD, timerIceWallCD,
	timerManaBombCD, timerResonantCD, timerTankMarkCD,
}
local paused = {}		-- [таймер] = остаток на момент паузы
local resumeList = {}
local WAVE_TIME = 4.2	-- волна от центра до ограждения: (34,2 - 0,47) / 8 м/с

mod.vb.sphereHold = false
mod.vb.sphereActive = false
mod.vb.hpStep = 1
mod.vb.bombsActive = 0
mod.vb.lastBombGone = 0

-- Пороги здоровья (по UNIT_HEALTH): предупреждения и пауза таймеров на сферу.
local hpSteps = { 0.78, 0.75, 0.68, 0.65, 0.43, 0.40, 0.38, 0.13 }

local function StartAbility(self, timer, time)
	if self.vb.sphereHold then
		paused[timer] = time
	else
		timer:Start(time)
	end
end

local function GetAbilityRemaining(self, timer)
	if self.vb.sphereHold then
		return paused[timer] or 0
	end
	return timer:GetRemaining() or 0
end

local function StopAbility(timer)
	timer:Stop()
	paused[timer] = nil
end

local function PauseAbilities(self)
	if self.vb.sphereHold then return end
	self.vb.sphereHold = true
	wipe(paused)
	for _, timer in ipairs(abilityTimers) do
		local left = timer:GetRemaining()
		if left and left > 0 then
			paused[timer] = left
			timer:Pause()
		end
	end
end

-- ResumeAbilities ядра: по возрастанию остатка, первый не раньше 1,5 с,
-- каждый следующий не раньше чем через 2 с после предыдущего.
local function ResumeAbilities(self)
	if not self.vb.sphereHold then return end
	self.vb.sphereHold = false
	wipe(resumeList)
	for timer, left in pairs(paused) do
		resumeList[#resumeList + 1] = { timer = timer, left = left }
	end
	wipe(paused)
	tsort(resumeList, function(a, b) return a.left < b.left end)
	local last
	for i = 1, #resumeList do
		local at = mmax(resumeList[i].left, 1.5)
		if last then
			at = mmax(at, last + 2)
		end
		resumeList[i].timer:Stop()
		resumeList[i].timer:Start(at)
		last = at
	end
	wipe(resumeList)
end

local function SphereExploded(self)
	if not self.vb.sphereActive then return end
	self.vb.sphereActive = false
	self:Unschedule(SphereExploded)
	timerSpherePull:Stop()
	specWarnWave:Show()
	specWarnWave:Play("jumpnow")
	self:Unschedule(ResumeAbilities)
	self:Schedule(WAVE_TIME, ResumeAbilities, self)
end

local function EnterPhase2(self)
	if self.vb.phase >= 2 then return end
	self:SetStage(2)
	warnPhase2:Show()
	warnPhase2:Play("ptwo")
	StartAbility(self, timerManaBombCD, 10)
	StartAbility(self, timerResonantCD, 5)
end

local function EnterPhase3(self)
	if self.vb.phase >= 3 then return end
	self:SetStage(3)
	warnPhase3:Show()
	warnPhase3:Play("pthree")
	StopAbility(timerManaBombCD)
end

local function EnterCollapse(self)
	if self.vb.phase >= 4 then return end
	self:SetStage(4)
	warnPhase4:Show()
	specWarnCollapse:Show()
	specWarnCollapse:Play("phasechange")
	StopAbility(timerOverloadCD)
	StopAbility(timerPolymorphCD)
	StopAbility(timerIceWallCD)
	StopAbility(timerManaBombCD)
	-- Осколок: min(остаток, 10 с).
	local left = GetAbilityRemaining(self, timerShardCD)
	if left <= 0 or left > shardCD[4] then
		StartAbility(self, timerShardCD, shardCD[4])
	end
	timerFrostWave:Start()
	timerCollapse:Start()
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.sphereHold = false
	self.vb.sphereActive = false
	self.vb.hpStep = 1
	self.vb.bombsActive = 0
	self.vb.lastBombGone = 0
	wipe(paused)
	timerShardCD:Start(12 - delay)
	timerOverloadCD:Start(16 - delay)
	timerPolymorphCD:Start(24 - delay)
	timerTankMarkCD:Start(38 - delay)
	timerIceWallCD:Start(50 - delay)
	berserkTimer:Start(546 - delay)
end

function mod:OnCombatEnd()
	wipe(paused)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 87209 then			-- Ледяной заслон
		specWarnIceWall:Show()
		specWarnIceWall:Play("killmob")
		StartAbility(self, timerIceWallCD, 45)
	elseif spellId == 87219 or spellId == 87228 then	-- Абсолютный ноль
		EnterPhase3(self)
		timerAbsoluteZero:Start()
		if self:AntiSpam(4, "zero") then
			specWarnAbsoluteZero:Show()
			specWarnAbsoluteZero:Play("findshelter")
		end
	elseif spellId == 87235 then		-- Коллапсирующая сфера: подготовка
		PauseAbilities(self)
		timerSpherePrecast:Start()
		specWarnSphere:Show()
		specWarnSphere:Play("justrun")
	elseif spellId == 87236 then		-- Коллапсирующая сфера: притяжение
		PauseAbilities(self)
		self.vb.sphereActive = true
		timerSpherePrecast:Stop()
		timerSpherePull:Start()
		-- Взрыв — по концу каста; запасной — по таймеру ядра (10 + 0,5 с).
		self:Unschedule(SphereExploded)
		self:Schedule(10.5, SphereExploded, self)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 87200 then			-- Перегрузка маны
		StartAbility(self, timerOverloadCD, 18)
	elseif spellId == 87201 then		-- Небесный осколок (каст метки)
		if self:AntiSpam(3, "shard") then
			specWarnShard:Show()
			specWarnShard:Play("helpsoak")
			timerShardFall:Start()
			StartAbility(self, timerShardCD, shardCD[self.vb.phase] or shardCD[1])
		end
	elseif spellId == 87219 or spellId == 87228 then	-- лед лег: осколок не раньше 6 с
		timerAbsoluteZero:Stop()
		if GetAbilityRemaining(self, timerShardCD) < 6 then
			StartAbility(self, timerShardCD, 6)
		end
	elseif spellId == 87223 then		-- Коллапс тайной магии
		EnterCollapse(self)
	elseif spellId == 87225 then		-- Ледяная волна
		timerFrostWave:Start()
	elseif spellId == 87236 then
		SphereExploded(self)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 87200 then
		local amount = args.amount or 1
		warnOverload:Show(args.destName, amount)
		if amount >= 3 then
			if args:IsPlayer() then
				specWarnOverloadStack:Show(amount)
				specWarnOverloadStack:Play("stackhigh")
			elseif self:IsTank() and not DBM:UnitDebuff("player", spellId) then
				specWarnOverloadTaunt:Show(args.destName)
				specWarnOverloadTaunt:Play("tauntboss")
			end
		end
	elseif spellId == 87201 then		-- запасной вход осколка: аура на метке
		self:SPELL_CAST_SUCCESS(args)
	elseif spellId == 87206 then		-- Нестабильная полиморфия
		if self:AntiSpam(5, "poly") then
			StartAbility(self, timerPolymorphCD, 42)
		end
		warnPolymorph:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			specWarnPolymorph:Show()
			specWarnPolymorph:Play("targetyou")
			timerPolymorphYou:Start()
		end
	elseif spellId == 87214 then		-- Мана-бомба (и каждая передача)
		EnterPhase2(self)
		-- Новое применение — когда бомб нет; прыжок с погибшего носителя
		-- (снятие и наложение подряд) за новое не считается.
		if self.vb.bombsActive == 0 and GetTime() - self.vb.lastBombGone > 1.5 then
			StartAbility(self, timerManaBombCD, 34)
		end
		self.vb.bombsActive = self.vb.bombsActive + 1
		warnManaBomb:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			specWarnManaBomb:Show()
			specWarnManaBomb:Play("targetyou")
			yellManaBomb:Yell()
			timerManaBombYou:Start()
		end
	elseif spellId == 87242 then		-- Резонирующая метка
		-- Танковая — на текущую цель босса (весь бой), случайные — с 65% и
		-- никогда не на текущую цель. Если цель не определилась, в фазе 1
		-- метка считается танковой, когда ее таймер почти истек (иначе это
		-- случайная метка пропущенного перехода на 65%).
		local tankMark = self:IsTanking(args.destName, nil, true, nil, args.sourceGUID, true) or
			(self.vb.phase < 2 and GetAbilityRemaining(self, timerTankMarkCD) <= 5)
		if tankMark then
			StartAbility(self, timerTankMarkCD, 38)
		else
			EnterPhase2(self)
			if self:AntiSpam(5, "rmark") then
				StartAbility(self, timerResonantCD, 30)
			end
		end
		warnResonantMark:CombinedShow(0.3, args.destName)
		timerResonantExplode:Start(args.destName)
		if args:IsPlayer() then
			specWarnMarkYou:Show()
			specWarnMarkYou:Play("runout")
			yellResonantMark:Yell()
		end
	elseif spellId == 87223 then		-- запасной вход Коллапса: аура на боссе
		EnterCollapse(self)
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 87206 then
		if args:IsPlayer() then
			timerPolymorphYou:Stop()
		end
	elseif spellId == 87214 then
		self.vb.bombsActive = mmax(self.vb.bombsActive - 1, 0)
		if self.vb.bombsActive == 0 then
			self.vb.lastBombGone = GetTime()
		end
		if args:IsPlayer() then
			timerManaBombYou:Stop()
		end
	elseif spellId == 87242 then		-- метку снимает взрыв: летят сферы
		timerResonantExplode:Stop(args.destName)
		if self:AntiSpam(3, "orbs") then
			specWarnOrbs:Show()
			specWarnOrbs:Play("watchorb")
		end
	end
end

function mod:SPELL_DAMAGE(_, _, _, destGUID, _, _, spellId, spellName)
	if spellId == 87239 then			-- Взрыв сферы
		SphereExploded(self)
	elseif destGUID == UnitGUID("player") and self:AntiSpam(3, "gtfo") then
		-- Нестабильная зона, Манаразлом, лед Абсолютного ноля
		specWarnGTFO:Show(spellName)
		specWarnGTFO:Play("watchfeet")
	end
end

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg:find(L.EmoteCollapse) then
		EnterCollapse(self)
	elseif msg:find(L.EmoteAbsoluteZero) then
		EnterPhase3(self)
	end
end

function mod:UNIT_HEALTH(uId)
	local step = self.vb.hpStep
	if step > #hpSteps or self:GetUnitCreatureId(uId) ~= 53080 then return end
	local hp = UnitHealth(uId) / mmax(UnitHealthMax(uId), 1)
	while step <= #hpSteps and hp <= hpSteps[step] do
		if step == 1 or step == 5 then
			warnSphereSoon:Show()
		elseif step == 2 or step == 6 then
			-- Порог сферы: ядро сразу замораживает таймеры способностей.
			PauseAbilities(self)
		elseif step == 3 then
			warnPhase2Soon:Show()
		elseif step == 4 then
			EnterPhase2(self)
		elseif step == 7 then
			warnPhase3Soon:Show()
		elseif step == 8 then
			warnPhase4Soon:Show()
		end
		step = step + 1
	end
	self.vb.hpStep = step
end
