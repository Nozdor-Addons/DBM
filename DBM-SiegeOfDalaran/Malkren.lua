--[[
	Надзиратель Малкрен (53046), Осада Даларана, 10/25 об. Тайминги одинаковы
	в обоих режимах, в 25 больше целей и зарядов. Источник: boss_overseer_malkren.cpp
	и siege_of_dalaran_data.h.

	Фаза 1 (от пулла):
	  Призрачный замах (фронт 60°, 8 м, урон делится) — 5 с, затем каждые 5 с;
	    не во время Пламенных цепей и не раньше 1 с после них.
	  Пламенные цепи — 10 с, затем каждые 15 с: каст 3 с — удар сектором
	    перед собой (15 м, 60°), затем каст 2,5 с — удар за спину.
	  Осадное клеймо (танк, +25% урона за заряд, 45 с) — 12 с, ждет конца цепей
	    (на пулле фактически 15,5 с), затем 20 с (сдвигается цепями до +5,5 с).
	  Кара печати (10: 2, 25: 5 не-танков, взрыв через 7 с, остается Зона порчи
	    до конца боя) — 26 с, затем 30 с.
	  Колодцы душ (10: 3, 25: 6; закрыть телом за 4 с) — 19 с, затем 30 с.
	Жертвоприношение (70% и 40%): Осадный барьер на боссе, клеймо/кара/колодцы
	  стоят, замах и цепи идут. Таймер мага 60 с: смерть мага — ритуал на
	  следующего, вторая смерть за бой — Казнь Даларана (вайп).
	  Ритуальный снаряд (10: 1, 25: 2) — 5 с, затем 10 с; метка 5 с, падение
	    через 8 с от метки; снаряд в цепи снимает заряд Ритуальной защиты.
	  Ритуальный разлом (3 луча, удар через 4 с) — 4 с (первое) / 3 с (второе),
	    затем перерыв 3 с после удара (период от 7 с, руны отодвигают).
	  Парные руны (10: 2, 25: 4 пары, 7 с) — 10 с, затем 20 с.
	  Цепи разбиты — маг освобожден, Малкрен оглушен на 3 с, затем фаза 2/3.
	Фаза 2 (от конца оглушения): клеймо 10 с / 20 с, кара 26 с, колодцы 19 с.
	Фаза 3 (после второго ритуала): Паника, Ярость (+20% скорости атаки),
	  разломы 3 с и далее весь бой; клеймо 8 с / 18 с, кара 26 с, колодцы 19 с.
	  На 20% — Последнее Жертвоприношение: 45 с до Казни Даларана, снаряды
	  5 с / 10 с (цепи неуязвимы — снаряд уводить от рейда).
	Берсерк — 585 с.
]]
local mod	= DBM:NewMod("Malkren", "DBM-SiegeOfDalaran", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(53046)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 87058 87431 87133",
	"SPELL_AURA_APPLIED 87050 87051 87059 87066 87067 87071 87083 87138 87124 87125 87126 87127 87128",
	"SPELL_AURA_APPLIED_DOSE 87050",
	"SPELL_DAMAGE 87055 87057 87077",
	"SPELL_MISSED 87055",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_HEALTH"
)

local GetTime, GetSpellInfo, UnitHealth, UnitHealthMax, UnitGUID, UnitName, UnitIsDeadOrGhost =
	GetTime, GetSpellInfo, UnitHealth, UnitHealthMax, UnitGUID, UnitName, UnitIsDeadOrGhost
local pairs, twipe = pairs, table.wipe

-- Основные способности
local warnBrand				= mod:NewStackAnnounce(87050, 2, nil, "Tank|Healer")
local warnPunish			= mod:NewTargetNoFilterAnnounce(87051, 3)
local warnSacrificeSoon		= mod:NewAnnounce("WarnSacrificeSoon", 2, 87067)
local warnMageDied			= mod:NewAnnounce("WarnMageDied", 4, 87067)
local warnRitualBroken		= mod:NewAnnounce("WarnRitualBroken", 2, 87083)
local warnPanic				= mod:NewSpellAnnounce(87138, 3)
local warnFinalSoon			= mod:NewAnnounce("WarnFinalSoon", 2, 87078)
local warnMissile			= mod:NewTargetNoFilterAnnounce(87071, 3)
local warnRunes				= mod:NewAnnounce("WarnPairedRunes", 3, 87124)

local specWarnChains		= mod:NewSpecialWarningDodge(87058, nil, nil, nil, 2, 2)
local specWarnChainsBack	= mod:NewSpecialWarning("SpecWarnChainsBack", nil, nil, nil, 1)
local specWarnBrandStack	= mod:NewSpecialWarningStack(87050, nil, 2, nil, nil, 1, 6)
local specWarnBrandTaunt	= mod:NewSpecialWarningTaunt(87050, nil, nil, nil, 1, 2)
local specWarnPunish		= mod:NewSpecialWarningMoveAway(87051, nil, nil, nil, 1, 2)
local yellPunish			= mod:NewYell(87051)
local specWarnWells			= mod:NewSpecialWarningSoak(87062, nil, nil, nil, 2, 2)
local specWarnGTFO			= mod:NewSpecialWarningGTFO(87055, nil, nil, nil, 1, 8)

-- Жертвоприношения
local specWarnSacrifice		= mod:NewSpecialWarning("SpecWarnSacrifice", nil, nil, nil, 2)
local specWarnMissileChains	= mod:NewSpecialWarning("SpecWarnMissileChains", nil, nil, nil, 3)
local specWarnMissileAway	= mod:NewSpecialWarningMoveAway(87071, nil, nil, nil, 3, 2)
local yellMissile			= mod:NewYell(87071)
local specWarnRune			= mod:NewSpecialWarning("SpecWarnPairedRune", nil, nil, nil, 3)
local specWarnEntity		= mod:NewSpecialWarning("SpecWarnEntity", "Dps", nil, nil, 1)
local specWarnFinal			= mod:NewSpecialWarning("SpecWarnFinalSacrifice", nil, nil, nil, 2)

local timerSwingCD			= mod:NewCDTimer(5, 87056, nil, "Tank", nil, 5)
local timerChainsCD			= mod:NewNextTimer(15, 87058, nil, nil, nil, 3)
local timerBrandCD			= mod:NewCDTimer(20, 87050, nil, "Tank|Healer", nil, 5)		-- 20 (18 в фазе 3), цепи сдвигают до +5,5
local timerPunishCD			= mod:NewNextTimer(30, 87051, nil, nil, nil, 3)
local timerWellsCD			= mod:NewNextTimer(30, 87062, nil, nil, nil, 3)
local timerStun				= mod:NewBuffActiveTimer(3, 87083, nil, nil, nil, 6)
local timerSacrifice		= mod:NewTimer(60, "TimerSacrifice", 87067, nil, nil, 6)
local timerFinalSacrifice	= mod:NewTimer(45, "TimerFinalSacrifice", 87078, nil, nil, 6)
local timerMissileCD		= mod:NewNextTimer(10, 87071, nil, nil, nil, 3)
local timerMissileFall		= mod:NewTargetTimer(8, 87071, nil, nil, nil, 3)
local timerRiftCD			= mod:NewCDTimer(7, 87076, nil, nil, nil, 3)				-- мин. 7, руны отодвигают
local timerRunesCD			= mod:NewTimer(20, "TimerPairedRunesCD", 87124, nil, nil, 3)
local timerRuneDetonate		= mod:NewTimer(7, "TimerRuneDetonate", 87139, nil, nil, 3)
local timerCollapse			= mod:NewCastTimer(10, 87133, nil, nil, nil, 1)

local berserkTimer			= mod:NewBerserkTimer(585)

mod.vb.inSacrifice = false
mod.vb.sacCount = 0
mod.vb.sacStart = 0
mod.vb.finalSac = false
mod.vb.warnedSoon = false

local runeCarriers = {}
local playerName = UnitName("player")

local RuneSpells = {
	[87124] = true, [87125] = true, [87126] = true, [87127] = true, [87128] = true
}

-- Начало лучей в журнале не видно (87076 скрыт): цикл по времени,
-- подстройка по урону разлома (удар + 3 с перерыва = новые лучи).
local function RiftCycle(self)
	timerRiftCD:Start(7)
	self:Schedule(7, RiftCycle, self)
end

local function StartRifts(self, first)
	self:Unschedule(RiftCycle)
	timerRiftCD:Start(first)
	self:Schedule(first, RiftCycle, self)
end

local function StopRifts(self)
	self:Unschedule(RiftCycle)
	timerRiftCD:Stop()
end

local function ShowRunePartner(self)
	for spellId, names in pairs(runeCarriers) do
		for i = 1, #names do
			if names[i] == playerName then
				local partner = names[i == 1 and 2 or 1] or "?"
				specWarnRune:Show((GetSpellInfo(spellId)), partner)
				return
			end
		end
	end
end

local function StartFinalSacrifice(self)
	if self.vb.finalSac then return end
	self.vb.finalSac = true
	specWarnFinal:Show()
	timerFinalSacrifice:Start()
	timerMissileCD:Start(5)
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.inSacrifice = false
	self.vb.sacCount = 0
	self.vb.sacStart = 0
	self.vb.finalSac = false
	self.vb.warnedSoon = false
	twipe(runeCarriers)
	timerSwingCD:Start(5 - delay)
	timerChainsCD:Start(10 - delay)
	timerBrandCD:Start(15.5 - delay)
	timerWellsCD:Start(19 - delay)
	timerPunishCD:Start(26 - delay)
	berserkTimer:Start(-delay)
end

function mod:OnCombatEnd()
	self:Unschedule(RiftCycle)
	twipe(runeCarriers)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 87058 then
		specWarnChains:Show()
		specWarnChains:Play("watchstep")
		timerChainsCD:Start()
	elseif args.spellId == 87431 then
		specWarnChainsBack:Show()
	elseif args.spellId == 87133 then
		if self:AntiSpam(2, "entity") then
			specWarnEntity:Show()
			timerCollapse:Start()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 87050 then
		local amount = args.amount or 1
		if args:IsPlayer() then
			if amount >= 2 then
				specWarnBrandStack:Show(amount)
				specWarnBrandStack:Play("stackhigh")
			else
				warnBrand:Show(args.destName, amount)
			end
		elseif amount >= 2 and not UnitIsDeadOrGhost("player") then
			-- Таунт, если свое клеймо спадет до следующего (через 20 с).
			local _, _, _, _, _, _, expireTime = DBM:UnitDebuff("player", args.spellName)
			if not expireTime or expireTime - GetTime() < 20 then
				specWarnBrandTaunt:Show(args.destName)
				specWarnBrandTaunt:Play("tauntboss")
			else
				warnBrand:Show(args.destName, amount)
			end
		else
			warnBrand:Show(args.destName, amount)
		end
		if self:AntiSpam(5, "brand") then
			timerBrandCD:Start(self:GetStage() == 3 and 18 or 20)
		end
	elseif spellId == 87051 then
		warnPunish:CombinedShow(0.3, args.destName)
		if self:AntiSpam(5, "punish") then
			timerPunishCD:Start()
		end
		if args:IsPlayer() then
			specWarnPunish:Show()
			specWarnPunish:Play("runout")
			yellPunish:Yell()
		end
	elseif (spellId == 87066 or spellId == 87059) and args:GetDestCreatureID() == 53046 then
		-- Осадный барьер ставится только в начале Жертвоприношения на 70%/40%.
		if self.vb.inSacrifice then return end
		self.vb.inSacrifice = true
		self.vb.sacCount = self.vb.sacCount + 1
		self.vb.sacStart = GetTime()
		self.vb.warnedSoon = false
		timerBrandCD:Stop()
		timerPunishCD:Stop()
		timerWellsCD:Stop()
		specWarnSacrifice:Show()
		timerSacrifice:Start()
		timerMissileCD:Start(5)
		timerRunesCD:Start(10)
		StartRifts(self, self.vb.sacCount == 1 and 4 or 3)
	elseif spellId == 87067 and args:GetDestCreatureID() == 53046 then
		if self.vb.inSacrifice then
			-- Повторное наложение посреди ритуала: маг погиб, цепи на следующем.
			if GetTime() - self.vb.sacStart > 5 then
				warnMageDied:Show()
				timerSacrifice:Start()
			end
		elseif self:GetStage() == 3 then
			StartFinalSacrifice(self)
		end
	elseif spellId == 87083 and args:GetDestCreatureID() == 53046 then
		-- Цепи разбиты: оглушение 3 с, затем новая фаза.
		self.vb.inSacrifice = false
		timerSacrifice:Stop()
		timerMissileCD:Stop()
		timerRunesCD:Stop()
		timerRuneDetonate:Stop()
		StopRifts(self)
		warnRitualBroken:Show()
		timerStun:Start()
		if timerChainsCD:GetRemaining() > 0 then
			timerChainsCD:AddTime(3)
		end
		if timerSwingCD:GetRemaining() > 0 then
			timerSwingCD:AddTime(3)
		end
		if self.vb.sacCount >= 2 then
			self:SetStage(3)
			timerBrandCD:Start(11)
		else
			self:SetStage(2)
			timerBrandCD:Start(13)
		end
		timerWellsCD:Start(22)
		timerPunishCD:Start(29)
	elseif spellId == 87138 and args:GetDestCreatureID() == 53046 then
		self:SetStage(3)
		warnPanic:Show()
		StartRifts(self, 3)
	elseif spellId == 87071 then
		warnMissile:CombinedShow(0.3, args.destName)
		timerMissileFall:Start(args.destName)
		if self:AntiSpam(3, "missile") then
			timerMissileCD:Start()
		end
		if args:IsPlayer() then
			if self.vb.finalSac or not self.vb.inSacrifice then
				specWarnMissileAway:Show()
				specWarnMissileAway:Play("runout")
			else
				specWarnMissileChains:Show()
			end
			yellMissile:Yell()
		end
	elseif RuneSpells[spellId] then
		if self:AntiSpam(3, "runes") then
			twipe(runeCarriers)
			warnRunes:Show()
			timerRunesCD:Start()
			timerRuneDetonate:Start()
			self:Schedule(0.3, ShowRunePartner, self)
		end
		runeCarriers[spellId] = runeCarriers[spellId] or {}
		local list = runeCarriers[spellId]
		list[#list + 1] = args.destName
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_DAMAGE(_, _, _, destGUID, _, _, spellId, spellName)
	if spellId == 87055 then
		if destGUID == UnitGUID("player") and self:AntiSpam(3, "gtfo") then
			specWarnGTFO:Show(spellName)
			specWarnGTFO:Play("watchfeet")
		end
	elseif spellId == 87057 then
		if self:AntiSpam(2, "swing") then
			timerSwingCD:Start()
		end
	elseif spellId == 87077 then
		if self:AntiSpam(2, "rift") and (self.vb.inSacrifice or self:GetStage() == 3) then
			StartRifts(self, 3)
		end
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg:find(L.EmoteSoulWells) then
		specWarnWells:Show()
		specWarnWells:Play("helpsoak")
		timerWellsCD:Start()
	elseif msg:find(L.EmoteFinalSacrifice) then
		StartFinalSacrifice(self)
	end
end

function mod:UNIT_HEALTH(uId)
	if self.vb.warnedSoon or self.vb.inSacrifice or self:GetUnitCreatureId(uId) ~= 53046 then return end
	local hp = UnitHealth(uId) / UnitHealthMax(uId)
	local stage = self:GetStage()
	if stage == 1 and hp <= 0.75 and hp > 0.70 then
		self.vb.warnedSoon = true
		warnSacrificeSoon:Show()
	elseif stage == 2 and hp <= 0.45 and hp > 0.40 then
		self.vb.warnedSoon = true
		warnSacrificeSoon:Show()
	elseif stage == 3 and not self.vb.finalSac and hp <= 0.25 and hp > 0.20 then
		self.vb.warnedSoon = true
		warnFinalSoon:Show()
	end
end
