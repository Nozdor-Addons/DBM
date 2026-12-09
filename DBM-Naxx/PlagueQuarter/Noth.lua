local mod	= DBM:NewMod("Noth", "DBM-Naxx", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15954)

mod:RegisterCombat("combat_yell", L.Pull)

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 29213 54835",
	"SPELL_AURA_APPLIED 29208 29209 29210 29211"
)

-- Балкон в 1:15, 2:45, 4:15... (каждые 90 с), фаза 15 с, в начале — волна из трех чумных воинов.
-- Проклятие в 0:20 и каждые 30 с, на балконе пропускается. Скачок (только 25) — через 26 с после
-- возврата на землю и каждые 30 с.
local warnTeleportNow	= mod:NewAnnounce("WarningTeleportNow", 3, 46573)
local warnTeleportSoon	= mod:NewAnnounce("WarningTeleportSoon", 1, 46573)
local warnCurse			= mod:NewSpellAnnounce(29213, 2)
local warnBlinkSoon		= mod:NewSoonAnnounce(29208, 1)
local warnBlink			= mod:NewSpellAnnounce(29208, 3)

local specWarnAdds		= mod:NewSpecialWarningAdds(29212, "-Healer", nil, nil, 1, 2)

local timerTeleport		= mod:NewTimer(75, "TimerTeleport", 46573, nil, nil, 6)
local timerTeleportBack	= mod:NewTimer(15, "TimerTeleportBack", 46573, nil, nil, 6)
local timerCurseCD		= mod:NewNextTimer(30, 29213, nil, nil, nil, 5, nil, DBM_COMMON_L.CURSE_ICON)
local timerBlink		= mod:NewNextTimer(30, 29208)
local enrageTimer		= mod:NewBerserkTimer(540)

local BALCONY_FIRST, BALCONY_PERIOD, BALCONY_DURATION = 75, 90, 15
local CURSE_FIRST, CURSE_PERIOD = 20, 30

mod.vb.pullTime = 0

-- ближайший момент ряда first + k * period, строго позже now
local function nextInSeries(now, first, period)
	if now < first then
		return first
	end
	return first + (math.floor((now - first) / period) + 1) * period
end

local function nextCurse(now)
	local curse = nextInSeries(now, CURSE_FIRST, CURSE_PERIOD)
	local balcony = now < BALCONY_FIRST and BALCONY_FIRST or BALCONY_FIRST + math.ceil((now - BALCONY_FIRST) / BALCONY_PERIOD) * BALCONY_PERIOD
	if curse >= balcony and curse < balcony + BALCONY_DURATION then
		curse = curse + CURSE_PERIOD
	end
	return curse
end

local function Ground(self)
	self:SetStage(1)
	warnTeleportNow:Show()
	local now = GetTime() - self.vb.pullTime
	local nextBalcony = nextInSeries(now, BALCONY_FIRST, BALCONY_PERIOD) - now
	timerTeleport:Start(nextBalcony)
	warnTeleportSoon:Schedule(nextBalcony - 10)
	timerCurseCD:Start(nextCurse(now) - now)
	if self:IsDifficulty("normal25") then
		timerBlink:Start(26)
		warnBlinkSoon:Schedule(21)
	end
end

local function Balcony(self)
	self:SetStage(2)
	warnTeleportNow:Show()
	specWarnAdds:Show()
	specWarnAdds:Play("killmob")
	timerCurseCD:Stop()
	timerBlink:Stop()
	warnBlinkSoon:Cancel()
	timerTeleportBack:Start(BALCONY_DURATION)
	warnTeleportSoon:Schedule(BALCONY_DURATION - 10)
	self:Schedule(BALCONY_DURATION, Ground, self)
	self:Schedule(BALCONY_PERIOD, Balcony, self)
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.pullTime = GetTime() - delay
	timerCurseCD:Start(CURSE_FIRST - delay)
	timerTeleport:Start(BALCONY_FIRST - delay)
	warnTeleportSoon:Schedule(BALCONY_FIRST - 10 - delay)
	enrageTimer:Start(-delay)
	if self:IsDifficulty("normal25") then
		timerBlink:Start(26 - delay)
		warnBlinkSoon:Schedule(21 - delay)
	end
	self:Schedule(BALCONY_FIRST - delay, Balcony, self)
end

function mod:OnCombatEnd()
	self:Unschedule(Balcony)
	self:Unschedule(Ground)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(29213, 54835) and self:AntiSpam(5, 1) then	-- Curse of the Plaguebringer
		warnCurse:Show()
		local now = GetTime() - self.vb.pullTime
		timerCurseCD:Start(nextCurse(now + 5) - now)--+5: запас на расхождение с моментом пулла
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(29208, 29209, 29210, 29211) and self:AntiSpam(5, 2) then -- Blink
		warnBlink:Show()
		timerBlink:Start()
		warnBlinkSoon:Schedule(25)
	end
end
