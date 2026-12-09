local mod	= DBM:NewMod("Sapphiron", "DBM-Naxx", 5)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15989)

mod:RegisterCombat("combat")
mod:SetModelScale(0.1)

mod:RegisterEventsInCombat(
--	"SPELL_CAST_START 28524",
	"SPELL_CAST_SUCCESS 28542 55665",
	"SPELL_AURA_APPLIED 28522 55699 28547",
	"CHAT_MSG_MONSTER_EMOTE",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_HEALTH"
)

--TODO, verify SPELL_CAST_START on retail to switch to it over emote, same as classicc era was done
local warnDrainLifeNow	= mod:NewSpellAnnounce(28542, 2)
local warnDrainLifeSoon	= mod:NewSoonAnnounce(28542, 1)
local warnIceBlock		= mod:NewTargetAnnounce(28522, 2)
local warnAirPhaseSoon	= mod:NewAnnounce("WarningAirPhaseSoon", 3, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp")
local warnAirPhaseNow	= mod:NewAnnounce("WarningAirPhaseNow", 4, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp")
local warnLanded		= mod:NewAnnounce("WarningLanded", 4, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp")

local specWarnLowHP		= mod:NewSpecialWarning("SpecWarnSapphLow")
local specWarnBlizzard	= mod:NewSpecialWarningGTFO(28547, nil, nil, nil, 1, 8)
local specWarnDeepBreath= mod:NewSpecialWarningSpell(28524, nil, nil, nil, 1, 2)
local yellIceBlock		= mod:NewYell(28522)

-- Взлет в 1:00, дальше через 60 с после приземления. Воздушная фаза: 2 глыбы в 10-ке, 3 в 25-ке,
-- Ледяное дыхание через 8,5 с после эмоции «глубоко вдыхает», через 2 с после взрыва — снова на земле.
-- Вытягивание жизни в 0:17 и каждые 24 с, воздушная фаза сдвигает его на 19,5 с. Ниже 11% не взлетает.
local timerDrainLife	= mod:NewCDTimer(24, 28542, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
local timerAirPhase		= mod:NewTimer(60, "TimerAir", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp", nil, nil, 6)
local timerLanding		= mod:NewTimer(20, "TimerLanding", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp", nil, nil, 6)
local timerIceBlast		= mod:NewCastTimer(8.5, 28524, nil, nil, nil, 2, DBM_COMMON_L.DEADLY_ICON)

local berserkTimer		= mod:NewBerserkTimer(900)

local FLIGHT_FIRST, FLIGHT_REPEAT = 60, 60
local BREATH_DELAY, BREATH_TO_GROUND = 8.5, 10.5
local GROUND_DELAY = 19.5

local warned_lowhp = false
mod.vb.isFlying = false

mod:AddRangeFrameOption("12")

local function Landing(self)
	self.vb.isFlying = false
	warnLanded:Show()
	if warned_lowhp then return end
	warnAirPhaseSoon:Schedule(FLIGHT_REPEAT - 10)
	timerAirPhase:Start(FLIGHT_REPEAT)
	if self.Options.RangeFrame then
		DBM.RangeCheck:Hide()
		self:Schedule(FLIGHT_REPEAT - 3, DBM.RangeCheck.Show, DBM.RangeCheck, 12)
	end
end

local function AirPhase(self)
	if self.vb.isFlying then return end
	self.vb.isFlying = true
	timerAirPhase:Cancel()
	warnAirPhaseSoon:Cancel()
	warnAirPhaseNow:Show()
	timerLanding:Start()
	-- наземные способности ждут конца воздушной фазы
	local drainLeft = timerDrainLife:GetRemaining()
	if drainLeft and drainLeft > 0 then
		warnDrainLifeSoon:Cancel()
		timerDrainLife:Start(drainLeft + GROUND_DELAY)
		warnDrainLifeSoon:Schedule(drainLeft + GROUND_DELAY - 5)
	end
end

function mod:OnCombatStart(delay)
	warned_lowhp = false
	self.vb.isFlying = false
	warnDrainLifeSoon:Schedule(12 - delay)
	timerDrainLife:Start(17 - delay)
	warnAirPhaseSoon:Schedule(FLIGHT_FIRST - 10 - delay)
	timerAirPhase:Start(FLIGHT_FIRST - delay)
	berserkTimer:Start(-delay)
	if self.Options.RangeFrame then
		self:Schedule(FLIGHT_FIRST - 3 - delay, DBM.RangeCheck.Show, DBM.RangeCheck, 12)
	end
end

function mod:OnCombatEnd()
	if self.Options.RangeFrame then
		DBM.RangeCheck:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 28522 then
		warnIceBlock:CombinedShow(0.5, args.destName)
		if args:IsPlayer() then
			yellIceBlock:Yell()
		end
	elseif args:IsSpellID(55699, 28547) and args:IsPlayer() and self:AntiSpam(1) then
		specWarnBlizzard:Show(args.spellName)
		specWarnBlizzard:Play("watchfeet")
	end
end

--[[
function mod:SPELL_CAST_START(args)
	--if args:IsSpellID(28524, 29318) then--NEEDS verification before deployed
		timerIceBlast:Start()
		timerLanding:Update(16.3, 28.5)--Probably not even needed, if base timer is more accurate
		self:Schedule(12.2, Landing, self)
		warnDeepBreath:Show()
		warnDeepBreath:Play("findshelter")
	end
end
--]]

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(28542, 55665) then -- Life Drain
		warnDrainLifeNow:Show()
		warnDrainLifeSoon:Schedule(19)
		timerDrainLife:Start()
	end
end

function mod:CHAT_MSG_MONSTER_EMOTE(msg)
	if msg == L.EmoteBreath or msg:find(L.EmoteBreath) then
		self:SendSync("DeepBreath")
	elseif msg == L.EmoteAir or msg:find(L.EmoteAir) then
		self:SendSync("AirPhase")
	elseif msg == L.EmoteGround or msg:find(L.EmoteGround) then
		self:SendSync("Landed")
	end
end
mod.CHAT_MSG_RAID_BOSS_EMOTE = mod.CHAT_MSG_MONSTER_EMOTE -- used to be a normal emote

function mod:UNIT_HEALTH(uId)
	if not warned_lowhp and self:GetUnitCreatureId(uId) == 15989 and UnitHealth(uId) / UnitHealthMax(uId) < 0.11 then
		warned_lowhp = true
		specWarnLowHP:Show()
		timerAirPhase:Cancel()
		warnAirPhaseSoon:Cancel()
	end
end

function mod:OnSync(event)
	if event == "AirPhase" then
		AirPhase(self)
	elseif event == "DeepBreath" and self:AntiSpam(10, 1) then
		AirPhase(self)
		timerIceBlast:Start()
		timerLanding:Update(20 - BREATH_TO_GROUND, 20)
		self:Unschedule(Landing)
		self:Schedule(BREATH_TO_GROUND, Landing, self)
		specWarnDeepBreath:Show()
		specWarnDeepBreath:Play("findshelter")
	elseif event == "Landed" and self.vb.isFlying then
		self:Unschedule(Landing)
		timerLanding:Stop()
		Landing(self)
	end
end
