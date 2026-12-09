local mod	= DBM:NewMod("Gluth", "DBM-Naxx", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15932)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 29685 28374 54426",
	"SPELL_AURA_APPLIED 28371 54427",
	"SPELL_AURA_REMOVED 28371 54427",
	"CHAT_MSG_RAID_BOSS_EMOTE"
)

-- Истребление в 0:55 и каждые 65 с (за 3 с эмоция босса), бешенство каждые 22 с, берсерк 6 мин

--TODO, is it really necessary to use SPELL_DAMAGE here?
--TODO, verify roar timer from naxx40.
--TODO, verify decimate timer is actually accurate for wrath (it certainly wasn't for naxx 40)
local warnEnrage		= mod:NewTargetNoFilterAnnounce(19451, 3, nil , "Healer|Tank|RemoveEnrage", 2)
local warnRoar			= mod:NewSpellAnnounce(29685, 2)
local warnDecimateSoon	= mod:NewSoonAnnounce(28374, 2)
local warnDecimateNow	= mod:NewSpellAnnounce(28374, 3)

local specWarnEnrage	= mod:NewSpecialWarningDispel(19451, "RemoveEnrage", nil, nil, 1, 6)

local timerEnrage		= mod:NewBuffActiveTimer(8, 19451, nil, nil, nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
local timerRoarCD		= mod:NewCDTimer(19.4, 29685, nil, nil, nil, 2)--19.4-22.5
local timerEnrageCD		= mod:NewNextTimer(22, 19451, nil, "Healer|Tank|RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
local timerDecimate		= mod:NewNextTimer(65, 28374, nil, nil, nil, 2)
local enrageTimer		= mod:NewBerserkTimer(360)

function mod:OnCombatStart(delay)
	enrageTimer:Start(-delay)
	timerEnrageCD:Start(22 - delay)
	timerDecimate:Start(55 - delay)
	warnDecimateSoon:Schedule(50 - delay)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 29685 then
		warnRoar:Show()
		timerRoarCD:Start()
	elseif args:IsSpellID(28374, 54426) and self:AntiSpam(20, 1) then
		warnDecimateNow:Show()
		timerDecimate:Start()
		warnDecimateSoon:Schedule(60)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(28371, 54427) then
		timerEnrageCD:Start()
		if self.Options.SpecWarn19451dispel then
			specWarnEnrage:Show(args.destName)
			specWarnEnrage:Play("enrage")
		else
			warnEnrage:Show(args.destName)
		end
		timerEnrage:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(28371, 54427) then
		timerEnrage:Stop()
	end
end

-- «%s готовится истребить всю плоть вокруг!» — за 3 с до Истребления
function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg == L.DecimateSoon or msg:find(L.DecimateSoon) then
		timerDecimate:Update(62, 65)
	end
end