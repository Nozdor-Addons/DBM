local mod	= DBM:NewMod("Anub'Rekhan", "DBM-Naxx", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15956)

mod:RegisterCombat("combat_yell", L.Pull1, L.Pull2)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 28785 54021",
	"SPELL_AURA_REMOVED 28785 54021"
)

local warningLocustSoon		= mod:NewSoonAnnounce(28785, 2)
local warningLocustFaded	= mod:NewFadesAnnounce(28785, 1)
--local warnImpale			= mod:NewTargetNoFilterAnnounce(28783, 3)

local specialWarningLocust	= mod:NewSpecialWarningSpell(28785, nil, nil, nil, 2, 2)
--local yellImpale			= mod:NewYell(28783)

-- Рой: каст 3 с в 0:40, повтор 60 с от начала каста, сам рой 10 с; с каждым роем — страж склепа
local timerLocustIn			= mod:NewCDTimer(60, 28785, nil, nil, nil, 6)
local timerLocustFade		= mod:NewBuffActiveTimer(10, 28785, nil, nil, nil, 6)
local enrageTimer			= mod:NewBerserkTimer(600)

mod:AddBoolOption("ArachnophobiaTimer", true, "timer", nil, nil, nil, "at1859")--Sad caveat that 10 and 25 man have own achievements and we have to show only 1 in GUI


function mod:OnCombatStart(delay)
	timerLocustIn:Start(40 - delay)
	warningLocustSoon:Schedule(35 - delay)
	enrageTimer:Start(-delay)
end

function mod:OnCombatEnd(wipe)
	if not wipe and self.Options.ArachnophobiaTimer then
		DBT:CreateBar(1200, L.ArachnophobiaTimer)
	end
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(28785, 54021) then  -- Locust Swarm
		specialWarningLocust:Show()
		specialWarningLocust:Play("aesoon")
		timerLocustFade:Start(13)--3 с каст + 10 с рой
		timerLocustIn:Start()
		warningLocustSoon:Cancel()
		warningLocustSoon:Schedule(55)
--	elseif args.spellId == 28783 then  -- Impale (56090?)
--		self:BossTargetScanner(args.sourceGUID, "ImpaleTarget", 0.1, 6)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(28785, 54021)
	and args.auraType == "BUFF" then
		warningLocustFaded:Show()
		timerLocustFade:Stop()
	end
end
