local mod	= DBM:NewMod("Maexxna", "DBM-Naxx", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15952)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 28622"
)

local sprayCD = 40

local warnWebWrap		= mod:NewTargetNoFilterAnnounce(28622, 2)
local warnWebSpraySoon	= mod:NewSoonAnnounce(29484, 1)
local warnWebSprayNow	= mod:NewSpellAnnounce(29484, 3)
local warnSpidersSoon	= mod:NewAnnounce("WarningSpidersSoon", 2, 17332)
local warnSpidersNow	= mod:NewAnnounce("WarningSpidersNow", 4, 17332)

local specWarnWebWrap	= mod:NewSpecialWarningSwitch(28622, "RangedDps", nil, nil, 1, 2)
local yellWebWrap		= mod:NewYellMe(28622)

local timerWebSpray		= mod:NewNextTimer(sprayCD, 29484, nil, nil, nil, 2)
-- Коконы в 0:25 и каждые 45 с (1 в 10-ке, 2 в 25-ке), оглушение коконов через 2 с
local timerWebWrap		= mod:NewNextTimer(45, 28622, nil, "RangedDps|Healer", nil, 3)
local timerSpider		= mod:NewTimer(30, "TimerSpider", 17332, nil, nil, 1)

local function Spiderlings(self)
	warnSpidersSoon:Schedule(35)
	warnSpidersNow:Schedule(40)
	timerSpider:Start(40)
	self:Unschedule(Spiderlings)
	self:Schedule(40, Spiderlings, self)
end

local function SprayLoop(self)
	warnWebSprayNow:Show()
	warnWebSpraySoon:Cancel()
	warnWebSpraySoon:Schedule(sprayCD - 5)
	timerWebSpray:Start(sprayCD)
	self:Unschedule(SprayLoop)
	self:Schedule(sprayCD, SprayLoop, self)
end

function mod:OnCombatStart(delay)
	local first = sprayCD - delay
	warnWebSpraySoon:Schedule(first - 5)
	timerWebSpray:Start(first)
	self:Schedule(first, SprayLoop, self)

	timerWebWrap:Start(27 - delay)

	warnSpidersSoon:Schedule(25 - delay)
	warnSpidersNow:Schedule(30 - delay)
	timerSpider:Start(30 - delay)
	self:Schedule(30 - delay, Spiderlings, self)
end

function mod:OnCombatEnd()
	self:Unschedule(SprayLoop)
	self:Unschedule(Spiderlings)
	warnWebSpraySoon:Cancel()
	timerWebSpray:Stop()
	timerSpider:Stop()
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 28622 then -- Web Wrap
		warnWebWrap:CombinedShow(0.5, args.destName)
		if self:AntiSpam(3, 2) then
			timerWebWrap:Start()
		end
		if args.destName == UnitName("player") then
			yellWebWrap:Yell()
		elseif not DBM:UnitDebuff("player", args.spellName) and self:AntiSpam(3, 1) then
			specWarnWebWrap:Show()
			specWarnWebWrap:Play("targetchange")
		end
	end
end

--[[
function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 29484 or args.spellId == 54124 or args.spellId == 54125 then
		self:Unschedule(SprayLoop)
		SprayLoop(self)
	end
end
]]
