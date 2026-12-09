local mod	= DBM:NewMod("Gothik", "DBM-Naxx", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(16060)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 28025 28026",
	"UNIT_DIED",
	"UNIT_HEALTH"
)

-- Шесть волн: 0:10, 0:22, 0:34, 0:46, 0:58, 1:10. Готик спускается, когда перебиты все волны
-- (с призраками) или в 1:30. После спуска переносится между половинами каждые 15 с,
-- на 30% открываются центральные ворота и переносы прекращаются.
local warnWaveNow		= mod:NewAnnounce("WarningWaveSpawned", 3, nil, false)
local warnWaveSoon		= mod:NewAnnounce("WarningWaveSoon", 2)
local warnRiderDown		= mod:NewAnnounce("WarningRiderDown", 4)
local warnKnightDown	= mod:NewAnnounce("WarningKnightDown", 2)
local warnPhase2		= mod:NewPhaseAnnounce(2, 3)
local warnTeleport		= mod:NewAnnounce("WarningTeleport", 2, 46573)
local warnGateOpen		= mod:NewAnnounce("WarningGateOpen", 3, 9484)

local timerPhase2		= mod:NewTimer(90, "TimerPhase2", 27082, nil, nil, 6)
local timerWave			= mod:NewTimer(12, "TimerWave", 5502, nil, nil, 1)
local timerTeleport		= mod:NewTimer(15, "TimerTeleport", 46573, nil, nil, 6)

mod.vb.wave = 0
mod.vb.gateOpen = false

local wavesNormal = {
	{2, L.Trainee, timer = 12},
	{2, L.Trainee, 1, L.Knight, timer = 12},
	{2, L.Trainee, 1, L.Knight, timer = 12},
	{2, L.Trainee, 1, L.Rider, timer = 12},
	{1, L.Knight, 1, L.Rider, timer = 12},
	{2, L.Trainee, 1, L.Knight, 1, L.Rider},
}

local wavesHeroic = {
	{3, L.Trainee, timer = 12},
	{3, L.Trainee, 2, L.Knight, timer = 12},
	{3, L.Trainee, 2, L.Knight, timer = 12},
	{3, L.Trainee, 1, L.Rider, timer = 12},
	{2, L.Knight, 1, L.Rider, timer = 12},
	{3, L.Trainee, 2, L.Knight, 1, L.Rider},
}

local waves = wavesNormal

local function getWaveString(wave)
	local waveInfo = waves[wave]
	if #waveInfo == 2 then
		return L.WarningWave1:format(unpack(waveInfo))
	elseif #waveInfo == 4 then
		return L.WarningWave2:format(unpack(waveInfo))
	elseif #waveInfo == 6 then
		return L.WarningWave3:format(unpack(waveInfo))
	end
end

local function NextWave(self)
	self.vb.wave = self.vb.wave + 1
	warnWaveNow:Show(self.vb.wave, getWaveString(self.vb.wave))
	local timer = waves[self.vb.wave].timer
	if timer then
		timerWave:Start(timer, self.vb.wave + 1)
		warnWaveSoon:Schedule(timer - 3, self.vb.wave + 1, getWaveString(self.vb.wave + 1))
		self:Schedule(timer, NextWave, self)
	end
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	if self:IsDifficulty("normal25") then
		waves = wavesHeroic
	else
		waves = wavesNormal
	end
	self.vb.wave = 0
	self.vb.gateOpen = false
	timerPhase2:Start(90 - delay)
	timerWave:Start(10 - delay, 1)
	warnWaveSoon:Schedule(7 - delay, 1, getWaveString(1))
	self:Schedule(10 - delay, NextWave, self)
end

function mod:OnTimerRecovery()
	if self:IsDifficulty("normal25") then
		waves = wavesHeroic
	else
		waves = wavesNormal
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(28025, 28026) and args:GetSrcCreatureID() == 16060 then
		if self.vb.phase == 1 then
			-- спуск: все волны перебиты раньше 1:30 или вышло время
			self:SetStage(2)
			self:Unschedule(NextWave)
			warnWaveSoon:Cancel()
			timerWave:Stop()
			timerPhase2:Stop()
			warnPhase2:Show()
		else
			warnTeleport:Show()
		end
		if not self.vb.gateOpen then
			timerTeleport:Start()
		end
	end
end

function mod:UNIT_HEALTH(uId)
	if not self.vb.gateOpen and self.vb.phase == 2 and self:GetUnitCreatureId(uId) == 16060
	and UnitHealth(uId) / UnitHealthMax(uId) < 0.3 then
		self.vb.gateOpen = true
		timerTeleport:Stop()
		warnGateOpen:Show()
	end
end

function mod:UNIT_DIED(args)
	if bit.band(args.destGUID:sub(0, 5), 0x00F) == 3 then
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 16126 then -- Unrelenting Rider
			warnRiderDown:Show()
		elseif cid == 16125 then -- Unrelenting Deathknight
			warnKnightDown:Show()
		end
	end
end
