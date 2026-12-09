local mod	= DBM:NewMod("Stoneroar", "DBM-SiegeOfDalaran", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(53060)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 87102 87110 87174 87176",
	"SPELL_CAST_SUCCESS 87100",
	"SPELL_AURA_APPLIED 87101 87106 87107 87117 87166 87185 87500 87501",
	"SPELL_AURA_APPLIED_DOSE 87101",
	"SPELL_AURA_REMOVED 87106 87107",
	"SPELL_DAMAGE 87114 87149",
	"SPELL_MISSED 87114",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_HEALTH"
)

-- Камнерев Живая Земля (в ядре — Зурамат, boss_zuramat_the_desolate.cpp).
-- Тайминги 10 и 25 об. одинаковы, разница только в числе целей.
-- От пулла: Сотрясение 12 (каст 2 с, прыжок в конце), откат 25;
-- Сокрушающий удар 14, откат 22 (Сломанные кости +25% физ. урона, 35 с, стаки);
-- Неудержимый разбег 18 (каст 6 с), откат 30, после Ярости 20;
-- Брошенный обломок 24 (метки 3 с, урон в 27), откат 36, целей 3/5;
-- Схватить 31, откат 42, целей 1/2, через 8 с + 3 с бросок в дальнего игрока;
-- Землетрясение 43 (каст 1,5 с + 8 колец по 1,5 с), откат 50, после Ярости 35;
-- Растоптанная земля под боссом каждые 10 с, лужа на 120 с.
-- По ХП: 75% и 35% - Каменные шипы (2/5 меток на игроках), 50% и 20% -
-- Тяжелая поступь (каст 3,5 с, укрытие за шипом, шипы потом рушатся).
-- Пока стоят шипы: Наэлектризованность (5/10 целей) через 5 с после
-- появления шипа, затем каждые 20 с.
-- 20%: Ярость - Схватить больше нет. Берсерк 7:48.
-- Таймеры ядра стоят во время разбега и оглушения, а события ждут конца
-- каста, поэтому откаты - минимумы.

local warnCrushingBlow		= mod:NewSpellAnnounce(87100, 2, nil, "Tank|Healer")
local warnBrokenBones		= mod:NewStackAnnounce(87101, 2, nil, "Tank|Healer")
local warnChargeTarget		= mod:NewTargetNoFilterAnnounce(87102, 4)
local warnBarrierStun		= mod:NewAnnounce("WarnBarrierStun", 1, 87106)
local warnGrabTargets		= mod:NewTargetNoFilterAnnounce(87107, 4)
local warnToss				= mod:NewTargetNoFilterAnnounce(87108, 4)
local warnSpikeTargets		= mod:NewTargetNoFilterAnnounce(87185, 3)
local warnSpikesSoon		= mod:NewSoonAnnounce(87185, 2)
local warnStompSoon			= mod:NewSoonAnnounce(87176, 2)
local warnElectrified		= mod:NewTargetNoFilterAnnounce(87500, 3)
local warnFurySoon			= mod:NewSoonAnnounce(87117, 2)
local warnFury				= mod:NewSpellAnnounce(87117, 3)

local specWarnTaunt			= mod:NewSpecialWarningTaunt(87101, nil, nil, nil, 1, 2)
local specWarnChargeYou		= mod:NewSpecialWarning("SpecWarnChargeYou", nil, nil, nil, 3, 2)
local yellCharge			= mod:NewYellMe(87102)
local specWarnTremor		= mod:NewSpecialWarningJump(87174, nil, nil, nil, 2, 2)
local specWarnEarthquake	= mod:NewSpecialWarningDodge(87110, nil, nil, nil, 2, 2)
local specWarnGrab			= mod:NewSpecialWarning("SpecWarnGrab", "Dps", nil, nil, 1, 2)
local specWarnToss			= mod:NewSpecialWarningDodge(87108, nil, nil, nil, 2, 2)
local specWarnSpikeYou		= mod:NewSpecialWarning("SpecWarnSpikeYou", nil, nil, nil, 1, 2)
local yellSpike				= mod:NewYellMe(87185)
local specWarnStomp			= mod:NewSpecialWarning("SpecWarnStomp", nil, nil, nil, 3, 2)
local specWarnElectrified	= mod:NewSpecialWarning("SpecWarnElectrified", nil, nil, nil, 3, 2)
local yellElectrified		= mod:NewYellMe(87500)
local specWarnGTFO			= mod:NewSpecialWarningGTFO(87149, nil, nil, nil, 1, 8)

local timerCrushingBlowCD	= mod:NewCDTimer(22, 87100, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerTremorCD			= mod:NewCDTimer(25, 87174, nil, nil, nil, 2)
local timerTremorCast		= mod:NewCastTimer(2, 87174, nil, nil, nil, 2)
local timerChargeCD			= mod:NewCDTimer(30, 87102, nil, nil, nil, 3)
local timerChargeCast		= mod:NewCastTimer(6, 87102, nil, nil, nil, 3)
local timerBarrierStun		= mod:NewBuffActiveTimer(6, 87106, nil, nil, nil, 6)
local timerDebrisCD			= mod:NewCDTimer(36, 87114, nil, nil, nil, 3)
local timerGrabCD			= mod:NewCDTimer(42, 87107, nil, nil, nil, 3)
local timerGrab				= mod:NewTargetTimer(11, 87107, nil, nil, nil, 3)
local timerToss				= mod:NewCastTimer(3, 87108, nil, nil, nil, 3)
local timerEarthquakeCD		= mod:NewCDTimer(50, 87110, nil, nil, nil, 2)
local timerEarthquake		= mod:NewBuffActiveTimer(14, 87110, nil, nil, nil, 2)
local timerStompCast		= mod:NewCastTimer(3.5, 87176, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerElectrified		= mod:NewNextTimer(20, 87500, nil, nil, nil, 3)
local berserkTimer			= mod:NewBerserkTimer(468)

local BOSS_ID = 53060

mod.vb.warnedSpikes1 = false
mod.vb.warnedStomp1 = false
mod.vb.warnedSpikes2 = false
mod.vb.warnedStomp2 = false
mod.vb.spikesUp = false
mod.vb.nextElectrified = 0

local grabTargets = {}
local spikeTargets = {}
local electrifiedTargets = {}

local function showGrabTargets(self)
	local names = table.concat(grabTargets, "< >")
	warnGrabTargets:Show(names)
	specWarnGrab:Show(names)
	specWarnGrab:Play("killmob")
	table.wipe(grabTargets)
end

local function showSpikeTargets()
	warnSpikeTargets:Show(table.concat(spikeTargets, "< >"))
	table.wipe(spikeTargets)
end

local function showElectrifiedTargets()
	warnElectrified:Show(table.concat(electrifiedTargets, "< >"))
	table.wipe(electrifiedTargets)
end

-- После удара Поступи уцелевшие шипы рушатся, цикл Наэлектризованности
-- больше не продолжается.
local function spikesShattered(self)
	self.vb.spikesUp = false
	self.vb.nextElectrified = 0
	timerElectrified:Stop()
end

-- Имя цели эмоции: аргумент target, а если его нет - участник рейда,
-- чье имя есть в тексте.
local function emoteTarget(msg, target)
	if target and target ~= "" then
		return DBM:GetUnitFullName(target) or target
	end
	local raid = GetNumRaidMembers()
	if raid > 0 then
		for i = 1, raid do
			local name = UnitName("raid" .. i)
			if name and msg:find(name, 1, true) then
				return name
			end
		end
	else
		for i = 1, GetNumPartyMembers() do
			local name = UnitName("party" .. i)
			if name and msg:find(name, 1, true) then
				return name
			end
		end
		local name = UnitName("player")
		if name and msg:find(name, 1, true) then
			return name
		end
	end
	return nil
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.warnedSpikes1 = false
	self.vb.warnedStomp1 = false
	self.vb.warnedSpikes2 = false
	self.vb.warnedStomp2 = false
	self.vb.spikesUp = false
	self.vb.nextElectrified = 0
	table.wipe(grabTargets)
	table.wipe(spikeTargets)
	table.wipe(electrifiedTargets)
	timerTremorCD:Start(12 - delay)
	timerCrushingBlowCD:Start(14 - delay)
	timerChargeCD:Start(18 - delay)
	-- Метки обломков в 24, урон (первое видимое событие) в 27.
	timerDebrisCD:Start(27 - delay)
	timerGrabCD:Start(31 - delay)
	timerEarthquakeCD:Start(43 - delay)
	berserkTimer:Start(-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 87102 then
		-- Откат разбега считается от начала каста.
		timerChargeCast:Start()
		timerChargeCD:Start(self:GetStage() == 2 and 20 or 30)
	elseif spellId == 87110 then
		specWarnEarthquake:Show()
		specWarnEarthquake:Play("watchstep")
		timerEarthquake:Start()
		timerEarthquakeCD:Start(self:GetStage() == 2 and 35 or 50)
	elseif spellId == 87174 then
		specWarnTremor:Show()
		specWarnTremor:Play("aesoon")
		timerTremorCast:Start()
		timerTremorCD:Start()
	elseif spellId == 87176 then
		specWarnStomp:Show()
		specWarnStomp:Play("findshelter")
		timerStompCast:Start()
		self:Unschedule(spikesShattered)
		self:Schedule(3.5, spikesShattered, self)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 87100 and self:AntiSpam(5, "crush") then
		warnCrushingBlow:Show()
		timerCrushingBlowCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 87101 then
		local amount = args.amount or 1
		warnBrokenBones:Show(args.destName, amount)
		-- Кости вешаются тем же ударом: запасной путь для таймера.
		if self:AntiSpam(5, "crush") then
			timerCrushingBlowCD:Start()
		end
		-- Удар раз в 22 с, дебафф 35 с: смена танка на 2 стаках.
		if amount >= 2 and not args:IsPlayer() and self:IsTank()
			and not DBM:UnitDebuff("player", args.spellName) then
			specWarnTaunt:Show(args.destName)
			specWarnTaunt:Play("tauntboss")
		end
	elseif spellId == 87106 then
		warnBarrierStun:Show()
		timerBarrierStun:Start()
	elseif spellId == 87107 then
		if self:AntiSpam(5, "grab") then
			timerGrabCD:Start()
		end
		timerGrab:Start(args.destName)
		grabTargets[#grabTargets + 1] = args.destName
		self:Unschedule(showGrabTargets)
		self:Schedule(0.3, showGrabTargets, self)
	elseif spellId == 87117 then
		self:SetStage(2)
		warnFury:Show()
		timerGrabCD:Stop()
		-- Ярость укорачивает оставшиеся откаты разбега и Землетрясения.
		if timerChargeCD:GetRemaining() > 20 then
			timerChargeCD:Stop()
			timerChargeCD:Start(20)
		end
		if timerEarthquakeCD:GetRemaining() > 35 then
			timerEarthquakeCD:Stop()
			timerEarthquakeCD:Start(35)
		end
	elseif spellId == 87166 then
		if args:IsPlayer() and self:AntiSpam(3, "gtfo") then
			specWarnGTFO:Show(args.spellName)
			specWarnGTFO:Play("watchfeet")
		end
	elseif spellId == 87185 then
		-- Метка 3 с, затем круг 4 с и шип; первая Наэлектризованность -
		-- через 5 с после появления шипа.
		if self:AntiSpam(5, "spikes") then
			self.vb.spikesUp = true
			self.vb.nextElectrified = GetTime() + 12.7
			timerElectrified:Start(12.7)
		end
		spikeTargets[#spikeTargets + 1] = args.destName
		self:Unschedule(showSpikeTargets)
		self:Schedule(0.3, showSpikeTargets)
		if args:IsPlayer() then
			specWarnSpikeYou:Show()
			specWarnSpikeYou:Play("runout")
			yellSpike:Yell()
		end
	elseif spellId == 87500 or spellId == 87501 then
		-- Плановая волна - не раньше ожидаемого срока; заражения от
		-- носителей между волнами таймер не трогают.
		local now = GetTime()
		if self.vb.spikesUp and now >= self.vb.nextElectrified - 2 then
			self.vb.nextElectrified = now + 20
			timerElectrified:Start()
		end
		electrifiedTargets[#electrifiedTargets + 1] = args.destName
		self:Unschedule(showElectrifiedTargets)
		self:Schedule(0.3, showElectrifiedTargets)
		if args:IsPlayer() then
			specWarnElectrified:Show()
			specWarnElectrified:Play("runout")
			yellElectrified:Yell()
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 87106 then
		timerBarrierStun:Stop()
	elseif spellId == 87107 then
		timerGrab:Stop(args.destName)
	end
end

function mod:SPELL_DAMAGE(_, _, _, destGUID, _, _, spellId, spellName)
	if spellId == 87114 then
		-- Урон приходит через 3 с после броска, откат 36 с от броска.
		if self:AntiSpam(10, "debris") then
			timerDebrisCD:Start(33)
		end
	elseif spellId == 87149 then
		if destGUID == UnitGUID("player") and self:AntiSpam(3, "gtfo") then
			specWarnGTFO:Show(spellName)
			specWarnGTFO:Play("watchfeet")
		end
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg, _, _, _, target)
	if not msg then return end
	if msg:find(L.EmoteCharge, 1, true) then
		local name = emoteTarget(msg, target)
		if name == UnitName("player") then
			specWarnChargeYou:Show()
			specWarnChargeYou:Play("targetyou")
			yellCharge:Yell()
		else
			warnChargeTarget:Show(name or "?")
		end
	elseif msg:find(L.EmoteToss, 1, true) then
		-- Схваченного бросают через 3 с в самого дальнего от него игрока.
		local name = emoteTarget(msg, target)
		warnToss:Show(name or "?")
		if self:AntiSpam(3, "toss") then
			specWarnToss:Show()
			specWarnToss:Play("watchstep")
			timerToss:Start()
		end
	end
end

function mod:UNIT_HEALTH(uId)
	if self:GetUnitCreatureId(uId) ~= BOSS_ID then return end
	local maxHp = UnitHealthMax(uId)
	if not maxHp or maxHp == 0 then return end
	local hp = UnitHealth(uId) / maxHp * 100
	if not self.vb.warnedSpikes1 and hp <= 79 and hp > 75 then
		self.vb.warnedSpikes1 = true
		warnSpikesSoon:Show()
	elseif not self.vb.warnedStomp1 and hp <= 54 and hp > 50 then
		self.vb.warnedStomp1 = true
		warnStompSoon:Show()
	elseif not self.vb.warnedSpikes2 and hp <= 39 and hp > 35 then
		self.vb.warnedSpikes2 = true
		warnSpikesSoon:Show()
	elseif not self.vb.warnedStomp2 and hp <= 24 and hp > 20 then
		self.vb.warnedStomp2 = true
		warnStompSoon:Show()
		warnFurySoon:Show()
	end
end
