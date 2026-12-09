local mod	= DBM:NewMod("Faerlina", "DBM-Naxx", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15953)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 28798 54100 28794 54099",
	"SPELL_AURA_REMOVED 28798 54100",
	"SPELL_CAST_SUCCESS 28796 54098",
	"UNIT_DIED"
)

-- Исступление в 0:45, дальше каждые 55 с, за 8 с до него появляется служитель.
-- Смерть служителя до исступления отменяет ближайшее, после — снимает активное.
local warnWorshipper		= mod:NewAnnounce("WarningWorshipper", 3, 28732, nil, nil, nil, 28732)
local warnEnrageCancelled	= mod:NewAnnounce("WarningEnrageCancelled", 1, 28131, nil, nil, nil, 28131)
local warnEnrageSoon		= mod:NewSoonAnnounce(28131, 3)
local warnEnrageNow			= mod:NewSpellAnnounce(28131, 4)

local specWarnWorshipper	= mod:NewSpecialWarningSwitch(28732, "-Healer", nil, nil, 1, 2)
local specWarnEnrage		= mod:NewSpecialWarningDefensive(28131, nil, nil, nil, 3, 2)
local specWarnGTFO			= mod:NewSpecialWarningGTFO(28794, nil, nil, nil, 1, 8)

local timerEnrage			= mod:NewNextTimer(55, 28131, nil, nil, nil, 6)
local timerWorshipper		= mod:NewTimer(47, "TimerWorshipper", 28732, nil, nil, 1)
local timerPoisonVolley		= mod:NewCDTimer(7, 54098, nil, nil, nil, 5)

local FRENZY_FIRST, FRENZY_REPEAT, WORSHIPPER_LEAD = 45, 55, 8

mod.vb.enraged = false
mod.vb.worshipperUp = false

local function Worshipper(self)
	self.vb.worshipperUp = true
	warnWorshipper:Show()
	specWarnWorshipper:Show()
	specWarnWorshipper:Play("killmob")
end

local function FrenzyCycle(self, first)
	local nextIn = first or FRENZY_REPEAT
	self.vb.worshipperUp = false
	timerEnrage:Start(nextIn)
	timerWorshipper:Start(nextIn - WORSHIPPER_LEAD)
	warnEnrageSoon:Schedule(nextIn - 5)
	self:Schedule(nextIn - WORSHIPPER_LEAD, Worshipper, self)
	self:Schedule(nextIn, FrenzyCycle, self)
end

function mod:OnCombatStart(delay)
	self.vb.enraged = false
	self.vb.worshipperUp = false
	FrenzyCycle(self, FRENZY_FIRST - delay)
	timerPoisonVolley:Start(7 - delay)
end

function mod:OnCombatEnd()
	self:Unschedule(FrenzyCycle)
	self:Unschedule(Worshipper)
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(28798, 54100) and args:GetDestCreatureID() == 15953 then -- Frenzy
		self.vb.enraged = true
		if self:IsTanking("player", "boss1", nil, true) then
			specWarnEnrage:Show()
			specWarnEnrage:Play("defensive")
		else
			warnEnrageNow:Show()
		end
	elseif args:IsSpellID(28794, 54099) and args:IsPlayer() then
		specWarnGTFO:Show(args.spellName)
		specWarnGTFO:Play("watchfeet")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(28798, 54100) and args:GetDestCreatureID() == 15953 then
		self.vb.enraged = false
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(28796, 54098) then -- Poison Bolt Volley, 7-15 с
		timerPoisonVolley:Start()
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 15953 then
		self:Unschedule(FrenzyCycle)
		self:Unschedule(Worshipper)
		warnEnrageSoon:Cancel()
	elseif cid == 16506 then -- Naxxramas Worshipper
		if self.vb.worshipperUp and not self.vb.enraged then
			warnEnrageSoon:Cancel()
			timerEnrage:Stop()
			warnEnrageCancelled:Show()
		end
		self.vb.worshipperUp = false
	end
end
