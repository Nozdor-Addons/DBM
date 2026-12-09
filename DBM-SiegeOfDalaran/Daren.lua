--[[
	Верховный сектант Дарен (entry 53070, в ядре — Талрен, boss_siege_magister_talren.cpp).
	Числа — 10 об. / 25 об., отсчет от пулла; повторы — от фактического применения.
	Фаза 1 (100–75%):
	  Раскол маны (танк, стаки 30 с)  15, затем каждые 18
	  Пламенный обстрел (метка 4 с + предупреждение 4 с, затем лужа)  9, затем 12 / 8 от метки
	  Тайный разлом (2 / 4 креста через 2,5 с, удар через 3,8 с)  14, затем 27 — в журнале не виден, по времени
	  Некротическая печать (1 / 2 цели, взрыв через 6 с, остается руна)  21, затем 31
	  Истребление (каст 6 с, сбивается только руной)  43, затем 46; не раньше 8 с после печати
	  Чародейская канонада (подготовка 1,5 с + канал 10 с)  55, затем 50; если рядом Истребление —
	    через 4 с после его конца; все, что подошло во время канонады, — через 2 с после нее
	75%: таймеры встают, доигрывают обстрелы, затем Омертвевшее обледенение (каст 5 с) — живы
	  только стоящие в Раскаленной земле.
	Фаза 2: таймеры продолжаются с остатка, добавляется Ледяной обстрел (3 с, затем как огненный).
	25%: таймеры встают, затем Тандем стихий (каст 5 с): Метка огня — в Раскаленную землю, Метка
	  льда — в Обледенелую, одна лужа на игрока.
	Фаза 3: Срыв контроля (+25% скорости каста: Истребление 4,8 с); печать 24, Истребление 36, разлом 20.
	Берсерк: 429 / 350 с.
]]
local mod	= DBM:NewMod("Daren", "DBM-SiegeOfDalaran", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(53070)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 87162 87187 87164 87188",
	"SPELL_CAST_SUCCESS 87150 87164 87188",
	"SPELL_AURA_APPLIED 87150 87267 87189 87155 87194 87196 87170",
	"SPELL_AURA_APPLIED_DOSE 87150",
	"SPELL_AURA_REMOVED 87155",
	"SPELL_DAMAGE 87161",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_HEALTH"
)

local UnitHealth, UnitHealthMax, GetItemCount = UnitHealth, UnitHealthMax, GetItemCount

local RUNE_ITEM = 56950
-- Все, что подошло во время канонады, срабатывает через 1,5 + 10 + 2 с от начала подготовки.
local AFTER_CANNONADE = 13.5

-- Раскол маны
local warnRupture			= mod:NewStackAnnounce(87150, 2, nil, "Tank|Healer")
local specWarnRuptureTaunt	= mod:NewSpecialWarningTaunt(87150, nil, nil, nil, 1, 2)
local timerRuptureCD		= mod:NewCDTimer(18, 87150, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
-- Обстрелы
local warnFlameBarrage		= mod:NewTargetNoFilterAnnounce(87267, 3)
local specWarnFlameBarrage	= mod:NewSpecialWarningMoveAway(87267, nil, nil, nil, 1, 2)
local yellFlameBarrage		= mod:NewYell(87267)
local timerFlameBarrageCD	= mod:NewCDTimer(12, 87267, nil, nil, nil, 3)
local warnFrostBarrage		= mod:NewTargetNoFilterAnnounce(87189, 3)
local specWarnFrostBarrage	= mod:NewSpecialWarningMoveAway(87189, nil, nil, nil, 1, 2)
local yellFrostBarrage		= mod:NewYell(87189)
local timerFrostBarrageCD	= mod:NewCDTimer(12, 87189, nil, nil, nil, 3)
-- Тайный разлом
local warnFissure			= mod:NewSpellAnnounce(87165, 3)
local timerFissureCD		= mod:NewCDTimer(27, 87165, nil, nil, nil, 3)
-- Некротическая печать и руна
local warnSeal				= mod:NewTargetNoFilterAnnounce(87155, 4)
local specWarnSeal			= mod:NewSpecialWarningMoveAway(87155, nil, nil, nil, 1, 2)
local yellSeal				= mod:NewYell(87155)
local warnRuneDropped		= mod:NewAnnounce("WarnRuneDropped", 2, 87160)
local timerSealExplode		= mod:NewTargetTimer(6, 87155, nil, nil, nil, 3)
local timerSealCD			= mod:NewCDTimer(31, 87155, nil, nil, nil, 3)
-- Истребление
local warnAnnihilation		= mod:NewSpellAnnounce(87162, 4)
local specWarnUseRune		= mod:NewSpecialWarning("SpecWarnUseRune", nil, nil, nil, 3, 2, nil, nil, 87160)
local warnInterrupted		= mod:NewAnnounce("WarnAnnihilationInterrupted", 2, 87160)
local timerAnnihilationCast	= mod:NewCastTimer(6, 87162, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerAnnihilationCD	= mod:NewCDTimer(46, 87162, nil, nil, nil, 2)
-- Чародейская канонада
local specWarnCannonade		= mod:NewSpecialWarningDodge(87167, nil, nil, nil, 2, 2)
local timerCannonade		= mod:NewBuffActiveTimer(11.5, 87167, nil, nil, nil, 3)
local timerCannonadeCD		= mod:NewCDTimer(50, 87167, nil, nil, nil, 3)
-- Переходы и фазы
local warnFrostSoon			= mod:NewSoonAnnounce(87164, 2)
local specWarnFrost			= mod:NewSpecialWarning("SpecWarnFrost", nil, nil, nil, 3, 2, nil, nil, 87164)
local timerFrostCast		= mod:NewCastTimer(5, 87164, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local warnTandemSoon		= mod:NewSoonAnnounce(87188, 2)
local warnTandem			= mod:NewSpellAnnounce(87188, 4)
local specWarnMarkFire		= mod:NewSpecialWarning("SpecWarnMarkFire", nil, nil, nil, 3, 2, nil, nil, 87194)
local specWarnMarkIce		= mod:NewSpecialWarning("SpecWarnMarkIce", nil, nil, nil, 3, 2, nil, nil, 87196)
local timerTandemCast		= mod:NewCastTimer(5, 87188, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local warnPhase2			= mod:NewPhaseAnnounce(2, 2)
local warnPhase3			= mod:NewPhaseAnnounce(3, 3)

local berserkTimer			= mod:NewBerserkTimer(429)

-- Таймеры способностей, которые в переходах стоят (в ядре _timers и КД обстрелов не убывают).
local abilityTimers = {
	timerRuptureCD, timerFlameBarrageCD, timerFrostBarrageCD, timerSealCD,
	timerAnnihilationCD, timerCannonadeCD
}

local function barrageCD(self)
	return self:IsDifficulty("normal25") and 8 or 12
end

local function restart(timer, t)
	timer:Stop()
	if t and t > 0 then
		timer:Start(t)
	end
end

local function scheduleFissure(self, t)
	self:UnscheduleMethod("Fissure")
	timerFissureCD:Stop()
	timerFissureCD:Start(t)
	self:ScheduleMethod(t, "Fissure")
end

function mod:Fissure()
	warnFissure:Show()
	scheduleFissure(self, self.vb.final and 20 or 27)
end

local function pauseTimers(self)
	if self.vb.paused then return end
	self.vb.paused = true
	for _, timer in ipairs(abilityTimers) do
		timer:Pause()
	end
	self.vb.fissureLeft = timerFissureCD:GetRemaining()
	self:UnscheduleMethod("Fissure")
	timerFissureCD:Pause()
end

local function resumeTimers(self)
	if not self.vb.paused then return end
	self.vb.paused = false
	for _, timer in ipairs(abilityTimers) do
		timer:Resume()
	end
	-- Обстрел в полете на момент 75/25% долетает до каста: после перехода остается только КД.
	local cd = barrageCD(self) - 8
	for _, timer in ipairs({timerFlameBarrageCD, timerFrostBarrageCD}) do
		if timer:GetRemaining() > cd then
			restart(timer, cd)
		end
	end
	if self.vb.fissureLeft and self.vb.fissureLeft > 0 then
		scheduleFissure(self, self.vb.fissureLeft)
	end
end

local function enterFinal(self)
	if self.vb.final then return end
	self.vb.final = true
	self.vb.tandemActive = false
	self:SetStage(3)
	warnPhase3:Show()
	resumeTimers(self)
	local seal = timerSealCD:GetRemaining()
	if seal > 24 then restart(timerSealCD, 24) end
	local anni = timerAnnihilationCD:GetRemaining()
	if anni > 36 then restart(timerAnnihilationCD, 36) end
	local fissure = timerFissureCD:GetRemaining()
	if fissure > 20 then scheduleFissure(self, 20) end
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.paused = false
	self.vb.final = false
	self.vb.frostWarned = false
	self.vb.tandemWarned = false
	self.vb.tandemActive = false
	self.vb.cannonadeDeferred = false
	self.vb.fissureLeft = 0
	berserkTimer:Start((self:IsDifficulty("normal25") and 350 or 429) - delay)
	timerFlameBarrageCD:Start(9 - delay)
	timerRuptureCD:Start(15 - delay)
	timerSealCD:Start(21 - delay)
	timerAnnihilationCD:Start(43 - delay)
	timerCannonadeCD:Start(55 - delay)
	scheduleFissure(self, 14 - delay)
end

function mod:AnnihilationStart()
	if not self:AntiSpam(2, 1) then return end
	local cast = self.vb.final and 4.8 or 6
	if GetItemCount(RUNE_ITEM) > 0 then
		specWarnUseRune:Show()
		specWarnUseRune:Play("useitem")
	else
		warnAnnihilation:Show()
	end
	timerAnnihilationCast:Start(cast)
	timerAnnihilationCD:Start(self.vb.final and 36 or 46)
	-- Канонада, подошедшая к Истреблению, ждет его конца + 4 с.
	local cannonade = timerCannonadeCD:GetRemaining()
	if cannonade <= cast then
		self.vb.cannonadeDeferred = true
		restart(timerCannonadeCD, cast + 4)
	end
end

function mod:CannonadeStart()
	if not self:AntiSpam(2, 2) then return end
	self.vb.cannonadeDeferred = false
	specWarnCannonade:Show()
	specWarnCannonade:Play("watchorb")
	timerCannonade:Start()
	timerCannonadeCD:Start()
	for _, timer in ipairs({timerRuptureCD, timerSealCD, timerAnnihilationCD, timerFlameBarrageCD}) do
		if timer:GetRemaining() < AFTER_CANNONADE then
			restart(timer, AFTER_CANNONADE)
		end
	end
	if self.vb.phase >= 2 and timerFrostBarrageCD:GetRemaining() < AFTER_CANNONADE then
		restart(timerFrostBarrageCD, AFTER_CANNONADE)
	end
	if timerFissureCD:GetRemaining() < AFTER_CANNONADE then
		scheduleFissure(self, AFTER_CANNONADE)
	end
end

function mod:FrostStart()
	if not self:AntiSpam(2, 3) then return end
	pauseTimers(self)
	specWarnFrost:Show()
	specWarnFrost:Play("findshelter")
	timerFrostCast:Start()
end

function mod:TandemStart()
	if not self:AntiSpam(2, 4) then return end
	pauseTimers(self)
	self.vb.tandemActive = true
	warnTandem:Show()
	timerTandemCast:Start()
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 87162 then
		self:AnnihilationStart()
	elseif spellId == 87187 then
		self:CannonadeStart()
	elseif spellId == 87164 then
		self:FrostStart()
	elseif spellId == 87188 then
		self:TandemStart()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 87150 then
		timerRuptureCD:Start()
	elseif spellId == 87164 and self.vb.phase == 1 then
		self:SetStage(2)
		warnPhase2:Show()
		resumeTimers(self)
		timerFrostBarrageCD:Start(3)
	elseif spellId == 87188 then
		enterFinal(self)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 87150 then
		local amount = args.amount or 1
		warnRupture:Show(args.destName, amount)
		if amount >= 2 and not args:IsPlayer() and self:IsTank() and not DBM:UnitDebuff("player", 87150) then
			specWarnRuptureTaunt:Show(args.destName)
			specWarnRuptureTaunt:Play("tauntboss")
		end
	elseif spellId == 87267 then
		timerFlameBarrageCD:Start(barrageCD(self))
		if args:IsPlayer() then
			specWarnFlameBarrage:Show()
			specWarnFlameBarrage:Play("runout")
			yellFlameBarrage:Yell()
		else
			warnFlameBarrage:Show(args.destName)
		end
	elseif spellId == 87189 then
		timerFrostBarrageCD:Start(barrageCD(self))
		if args:IsPlayer() then
			specWarnFrostBarrage:Show()
			specWarnFrostBarrage:Play("runout")
			yellFrostBarrage:Yell()
		else
			warnFrostBarrage:Show(args.destName)
		end
	elseif spellId == 87155 then
		warnSeal:CombinedShow(0.3, args.destName)
		timerSealExplode:Start(args.destName)
		if args:IsPlayer() then
			specWarnSeal:Show()
			specWarnSeal:Play("runout")
			yellSeal:Yell()
		end
		if self:AntiSpam(5, 5) then
			timerSealCD:Start(self.vb.final and 24 or 31)
			-- Истребление не раньше 8 с после печати.
			if timerAnnihilationCD:GetRemaining() < 8 then
				restart(timerAnnihilationCD, 8)
			end
		end
	elseif (spellId == 87194 or spellId == 87196) and self.vb.tandemActive and args:IsPlayer() then
		-- Метку огня в обледенении получают уже укрытые — там предупреждение не нужно.
		if spellId == 87194 then
			specWarnMarkFire:Show()
		else
			specWarnMarkIce:Show()
		end
	elseif spellId == 87170 then
		enterFinal(self)
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 87155 then
		timerSealExplode:Stop(args.destName)
		if self:AntiSpam(3, 6) then
			warnRuneDropped:Show()
		end
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destName, _, spellId)
	-- Отдача руны приходит только тому, кто сбил Истребление.
	if spellId == 87161 and self:AntiSpam(3, 7) then
		timerAnnihilationCast:Stop()
		warnInterrupted:Show(destName)
		if self.vb.cannonadeDeferred then
			restart(timerCannonadeCD, 4)
		end
	end
end

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg:find(L.EmoteAnnihilation, 1, true) then
		self:AnnihilationStart()
	elseif msg:find(L.EmoteCannonade, 1, true) then
		self:CannonadeStart()
	elseif msg:find(L.EmoteFrost, 1, true) then
		self:FrostStart()
	elseif msg:find(L.EmoteTandem, 1, true) then
		self:TandemStart()
	end
end

function mod:UNIT_HEALTH(uId)
	if self:GetUnitCreatureId(uId) ~= 53070 then return end
	local hp = UnitHealth(uId) / UnitHealthMax(uId) * 100
	if self.vb.phase == 1 then
		if not self.vb.frostWarned and hp <= 80 then
			self.vb.frostWarned = true
			warnFrostSoon:Show()
		end
		if hp < 75 then
			pauseTimers(self)
		end
	elseif self.vb.phase == 2 then
		if not self.vb.tandemWarned and hp <= 30 then
			self.vb.tandemWarned = true
			warnTandemSoon:Show()
		end
		if hp < 25 then
			pauseTimers(self)
		end
	end
end
