local mod	= DBM:NewMod("Heigan", "DBM-Naxx", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(15936)

mod:RegisterCombat("combat_yell", L.Pull)

-- Наземная фаза 65 с, танец на платформе 20 с (извержения на 3, 7, 11, 15 и 19 с)
local GROUND_PHASE, DANCE_PHASE = 65, 20

local warnTeleportSoon			= mod:NewAnnounce("WarningTeleportSoon", 2, 46573)
local warnTeleportNow			= mod:NewAnnounce("WarningTeleportNow", 3, 46573)
local warnPlagueCloudEnd		= mod:NewEndAnnounce(30122, 1)

local timerTeleport				= mod:NewTimer(GROUND_PHASE, "TimerTeleport", 46573, nil, nil, 6)
local timerPlagueCloud			= mod:NewBuffActiveTimer(DANCE_PHASE, 30122, nil, nil, nil, 6)

function mod:DancePhase()
	timerPlagueCloud:Start()
	warnTeleportSoon:Schedule(DANCE_PHASE - 5, 5)
	warnPlagueCloudEnd:Schedule(DANCE_PHASE)
	self:ScheduleMethod(DANCE_PHASE, "BackInRoom", GROUND_PHASE)
	self:SetStage(2)
end

function mod:BackInRoom(time)
	timerTeleport:Show(time)
	warnTeleportSoon:Schedule(time - 10, 10)
	warnTeleportNow:Schedule(time)
	self:ScheduleMethod(time, "DancePhase")
	self:SetStage(1)
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self:BackInRoom(GROUND_PHASE - delay)
end
