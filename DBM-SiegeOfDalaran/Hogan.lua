-- Осада Даларана, босс 1: Вестник смерти Хоган (в ядре — Морвен, entry 53000).
-- Источник: Core src/server/scripts/Northrend/SiegeOfDalaran/boss_morven_blackbone.cpp,
-- siege_of_dalaran_data.h (Value::*, Const::*). 10 и 25 об., героика нет.
--
-- Хронология (от пулла; события ядра не исполняются, пока босс кастует —
-- единственный каст со временем у босса: Восстаньте, 2 с):
--   Фаза 1 (100–60 %):
--     Похищение души (пары)   10 с, один раз; пары держатся весь бой, после
--                              Разрыва души та же пара связывается через 45 с.
--                              10 об.: 2 пары (первая — два танка), 25 об.: 5 пар.
--                              25 об.: Якорь души на текущей цели босса (с 2 с).
--     Погребальный знак       12 с, далее 24 с; 5/10 целей, 5 с, потом зона 6 м
--                              и через 3 с снаряд + труп в точке зоны.
--     Тлен костей (танк)      16 с, далее 20 с; 32 с, +50 % урона за стак.
--     Мертвые воды            24 с, далее 35 с; 3/6 масс, наведение 3 с + 1 с,
--                              потом полет по линии, лужа остается до конца боя.
--     Восстаньте (каст 2 с)   46 с, далее 48 с (только если есть трупы).
--     Берсерк                 481 с.
--   Переход «Погребение Даларана» (60 %): босс неуязвим, в центре; 3/5
--     ритуальных узлов убить за 36/40 с (плюс до последней Вспышки гнили + 3 с),
--     иначе гибель рейда и сброс. Метка гнили (Единение некроманта): 5 с от
--     начала, далее 13 с, 3/6 целей по 5 с. Погребальный знак — раз в 12 с.
--     Мертвые воды и Тлен костей продолжаются.
--   Фаза 2 (после узлов, до 30 %): Восстаньте через 10 с, далее 48 с;
--     Сгустки крови через 7 с, далее от 35 с (волна ждет, пока исчезнет прошлая).
--   Фаза 3 (30 %): Восстаньте больше нет; трупы взрываются (метка на трупе
--     через 2 с, первый взрыв через 4 с, далее каждые 3 с, радиус 7 м).
local mod	= DBM:NewMod("Hogan", "DBM-SiegeOfDalaran", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("20261209000000")
mod:SetCreatureID(53000)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 87005",
	"SPELL_CAST_SUCCESS 87262",
	"SPELL_AURA_APPLIED 87000 87001 87017 87022 87024 87027 87032 87038 87269",
	"SPELL_AURA_APPLIED_DOSE 87000 87022 87269",
	"SPELL_AURA_REMOVED 87027",
	"SPELL_DAMAGE 87020 87033 87036 87043",
	"SPELL_MISSED 87033 87036 87043",
	"UNIT_DIED",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"CHAT_MSG_RAID_BOSS_WHISPER",
	"CHAT_MSG_MONSTER_YELL",
	"UNIT_HEALTH"
)

-- Тлен костей (танки)
local warnBoneRot			= mod:NewStackAnnounce(87000, 2, nil, "Tank|Healer")
local specWarnBoneRot		= mod:NewSpecialWarningStack(87000, nil, 2, nil, nil, 1, 6)
local specWarnBoneRotTaunt	= mod:NewSpecialWarningTaunt(87000, nil, nil, nil, 1, 2)
local timerBoneRot			= mod:NewTargetTimer(32, 87000, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBoneRotCD		= mod:NewCDTimer(20, 87000, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
-- Погребальный знак
local warnBurialMark		= mod:NewTargetNoFilterAnnounce(87001, 3)
local specWarnBurialMark	= mod:NewSpecialWarningMoveAway(87001, nil, nil, nil, 1, 2)
local yellBurialMark		= mod:NewYellMe(87001)
local timerBurialMarkFades	= mod:NewBuffFadesTimer(5, 87001, nil, nil, nil, 3)
local timerBurialMarkCD		= mod:NewCDTimer(24, 87001, nil, nil, nil, 3)
-- Восстаньте
local specWarnRise			= mod:NewSpecialWarningAdds(87005, "-Healer", nil, nil, 1, 2)
local timerRiseCast			= mod:NewCastTimer(2, 87005, nil, nil, nil, 1)
local timerRiseCD			= mod:NewCDTimer(48, 87005, nil, nil, nil, 1)
-- Похищение души
local warnSoulSiphon		= mod:NewTargetNoFilterAnnounce(87017, 3)
local specWarnSoulLink		= mod:NewSpecialWarning("SpecWarnSoulLink", nil, nil, nil, 1, 2, nil, 87017)
local timerSoulSiphon		= mod:NewNextTimer(10, 87017, nil, nil, nil, 3)
local warnSoulRupture		= mod:NewTargetNoFilterAnnounce(87020, 4)
local warnDefiledSoul		= mod:NewStackAnnounce(87022, 2)
-- Мертвые воды
local specWarnDeadWaters	= mod:NewSpecialWarningDodge(87025, nil, nil, nil, 2, 2)
local timerDeadWatersLaunch	= mod:NewCastTimer(4, 87025, nil, nil, nil, 3)
local timerDeadWatersCD		= mod:NewCDTimer(35, 87025, nil, nil, nil, 3)
-- Погребение Даларана (переход на 60 %)
local warnBurialSoon		= mod:NewSoonAnnounce(87027, 2)
local warnBurial			= mod:NewSpellAnnounce(87027, 4)
local specWarnRitualNodes	= mod:NewSpecialWarningSwitch(87029, "-Healer", nil, nil, 3, 2)
local warnNodeKilled		= mod:NewAnnounce("WarnNodeKilled", 1, 87029)
local warnBurialEnd			= mod:NewEndAnnounce(87027, 2)
local timerBurialFail		= mod:NewTimer(36, "TimerBurialFail", 87027, nil, nil, 6, DBM_COMMON_L.DEADLY_ICON)
-- Метка гнили (только на Погребении)
local warnRotMark			= mod:NewTargetNoFilterAnnounce(87038, 3)
local specWarnRotMark		= mod:NewSpecialWarningMoveAway(87038, nil, nil, nil, 1, 2)
local yellRotMark			= mod:NewYellMe(87038)
local timerRotMarkFades		= mod:NewBuffFadesTimer(5, 87038, nil, nil, nil, 3)
local timerRotMarkCD		= mod:NewCDTimer(13, 87038, nil, nil, nil, 3)
-- Сгустки крови (после Погребения)
local specWarnBloodClots	= mod:NewSpecialWarningSpell(87262, nil, nil, nil, 2, 2)
local specWarnBloodVuln		= mod:NewSpecialWarningStack(87269, nil, 3, nil, nil, 1, 6)
local timerBloodClotsCD		= mod:NewCDTimer(35, 87262, nil, nil, nil, 3)
-- Взрыв трупов (30 %)
local warnCorpseSoon		= mod:NewSoonAnnounce(87033, 2)
local specWarnCorpseBlast	= mod:NewSpecialWarningDodge(87033, nil, nil, nil, 2, 2)
local timerCorpseBlast		= mod:NewCastTimer(4, 87033, nil, nil, nil, 2)
-- Лужи Мертвых вод, Гниющие останки голема, взрыв трупа под ногами
local specWarnGTFO			= mod:NewSpecialWarningGTFO(87036, nil, nil, nil, 1, 8)

local berserkTimer			= mod:NewBerserkTimer(481)

local UnitHealth, UnitHealthMax, UnitIsDeadOrGhost = UnitHealth, UnitHealthMax, UnitIsDeadOrGhost
local strfind, mmax = string.find, math.max

mod.vb.nodesLeft = 0
mod.vb.burialFailed = false
mod.vb.siphonDone = false
mod.vb.warnedBurial = false
mod.vb.warnedFinal = false

local function SiphonDone(self)
	self.vb.siphonDone = true
end

-- Шепот с именем напарника не пришел — предупреждаем без имени.
local function SoulLinkFallback()
	specWarnSoulLink:Show(L.PartnerUnknown)
	specWarnSoulLink:Play("targetyou")
end

local function BurialStart(self)
	if self.vb.phase ~= 1 then return end
	self:SetStage(2)
	self.vb.burialFailed = false
	self.vb.nodesLeft = self:IsDifficulty("normal25") and 5 or 3
	warnBurialSoon:Cancel()
	warnBurial:Show()
	specWarnRitualNodes:Show()
	specWarnRitualNodes:Play("killmob")
	timerBurialFail:Start(self:IsDifficulty("normal25") and 40 or 36)
	timerRotMarkCD:Start(5)
	-- Восстаньте на Погребении ждет; после него — через 10 с.
	timerRiseCD:Stop()
	-- Знак на Погребении раз в 12 с: ожидание длиннее сокращается до 12.
	if timerBurialMarkCD:GetRemaining() > 12 then
		timerBurialMarkCD:Stop()
		timerBurialMarkCD:Start(12)
	end
end

local function BurialEnd(self)
	if self.vb.phase ~= 2 or self.vb.burialFailed then return end
	self:SetStage(3)
	warnBurialEnd:Show()
	timerBurialFail:Stop()
	timerRotMarkCD:Stop()
	timerRiseCD:Start(10)
	timerBloodClotsCD:Start(7)
end

local function FinalStart(self, firstBlast)
	if self.vb.phase ~= 3 then return end
	self:SetStage(4)
	warnCorpseSoon:Cancel()
	timerRiseCD:Stop()
	specWarnCorpseBlast:Show()
	specWarnCorpseBlast:Play("watchstep")
	timerCorpseBlast:Start(firstBlast)
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.nodesLeft = 0
	self.vb.burialFailed = false
	self.vb.siphonDone = false
	self.vb.warnedBurial = false
	self.vb.warnedFinal = false
	timerSoulSiphon:Start(10 - delay)
	timerBurialMarkCD:Start(12 - delay)
	timerBoneRotCD:Start(16 - delay)
	timerDeadWatersCD:Start(24 - delay)
	timerRiseCD:Start(46 - delay)
	berserkTimer:Start(-delay)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 87005 then -- Восстаньте
		specWarnRise:Show()
		specWarnRise:Play("killmob")
		timerRiseCast:Start()
		timerRiseCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 87262 and self:AntiSpam(10, "BloodClots") then -- Сгустки крови
		specWarnBloodClots:Show()
		specWarnBloodClots:Play("watchstep")
		timerBloodClotsCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 87000 then -- Тлен костей
		local amount = args.amount or 1
		timerBoneRot:Start(args.destName)
		if self:AntiSpam(5, "BoneRot") then
			timerBoneRotCD:Start()
		end
		if amount >= 2 then
			if args:IsPlayer() then
				specWarnBoneRot:Show(amount)
				specWarnBoneRot:Play("stackhigh")
			elseif self:IsTank() and not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
				specWarnBoneRotTaunt:Show(args.destName)
				specWarnBoneRotTaunt:Play("tauntboss")
			else
				warnBoneRot:Show(args.destName, amount)
			end
		else
			warnBoneRot:Show(args.destName, amount)
		end
	elseif spellId == 87001 then -- Погребальный знак
		warnBurialMark:CombinedShow(0.5, args.destName)
		if self:AntiSpam(5, "BurialMark") then
			timerBurialMarkCD:Start(self.vb.phase == 2 and 12 or 24)
		end
		if args:IsPlayer() then
			specWarnBurialMark:Show()
			specWarnBurialMark:Play("runout")
			yellBurialMark:Yell()
			timerBurialMarkFades:Start()
		end
	elseif spellId == 87017 then -- Похищение души
		-- Список пар — только при первой связке; повторные связки (после
		-- разрыва, воскрешения, смены танка) — только шепот напарнику.
		if not self.vb.siphonDone then
			warnSoulSiphon:CombinedShow(1, args.destName)
			if self:AntiSpam(5, "SoulSiphon") then
				timerSoulSiphon:Stop()
				self:Schedule(2, SiphonDone, self)
			end
		end
		if args:IsPlayer() then
			self:Unschedule(SoulLinkFallback)
			self:Schedule(1, SoulLinkFallback)
		end
	elseif spellId == 87022 and args:GetDestCreatureID() == 53000 then -- Оскверненная душа
		warnDefiledSoul:Show(args.destName, args.amount or 1)
	elseif spellId == 87024 and self:AntiSpam(10, "DeadWaters") then -- наведение массы (запасной путь к эмоции)
		specWarnDeadWaters:Show()
		specWarnDeadWaters:Play("watchstep")
		timerDeadWatersLaunch:Start()
		timerDeadWatersCD:Start()
	elseif spellId == 87027 and args:GetDestCreatureID() == 53000 and self:AntiSpam(10, "Burial") then
		BurialStart(self)
	elseif spellId == 87032 and self.vb.phase == 3 then -- метка взрыва на трупе: до взрыва 2 с
		FinalStart(self, 2)
	elseif spellId == 87038 then -- Метка гнили
		warnRotMark:CombinedShow(0.5, args.destName)
		-- Отложенные метки (ждали конца Погребального знака) приходят до 5 с позже.
		if self:AntiSpam(8, "RotMark") then
			timerRotMarkCD:Start()
		end
		if args:IsPlayer() then
			specWarnRotMark:Show()
			specWarnRotMark:Play("runout")
			yellRotMark:Yell()
			timerRotMarkFades:Start()
		end
	elseif spellId == 87269 and args:IsPlayer() then -- Впитанная кровь
		local amount = args.amount or 1
		if amount >= 3 then
			specWarnBloodVuln:Show(amount)
			specWarnBloodVuln:Play("stackhigh")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 87027 and args:GetDestCreatureID() == 53000 then
		-- При провале аура тоже снимается (сброс); провал отменит это по крику.
		self:Unschedule(BurialEnd)
		self:Schedule(0.5, BurialEnd, self)
	end
end

function mod:SPELL_DAMAGE(args)
	local spellId = args.spellId
	if spellId == 87020 then -- Разрыв души
		warnSoulRupture:CombinedShow(0.5, args.destName)
	elseif args:IsPlayer() and self:AntiSpam(2, "GTFO") then -- 87033, 87036, 87043
		specWarnGTFO:Show(args.spellName)
		specWarnGTFO:Play("watchfeet")
	end
end

function mod:SPELL_MISSED(args)
	if args:IsPlayer() and self:AntiSpam(2, "GTFO") then
		specWarnGTFO:Show(args.spellName)
		specWarnGTFO:Play("watchfeet")
	end
end

function mod:UNIT_DIED(args)
	if args:GetDestCreatureID() == 53016 and self.vb.phase == 2 then -- Ритуальный узел
		self.vb.nodesLeft = mmax(self.vb.nodesLeft - 1, 0)
		warnNodeKilled:Show(self.vb.nodesLeft)
	end
end

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if strfind(msg, L.EmoteBurial, 1, true) then
		if self:AntiSpam(10, "Burial") then
			BurialStart(self)
		end
	elseif strfind(msg, L.EmoteDeadWaters, 1, true) then
		if self:AntiSpam(10, "DeadWaters") then
			specWarnDeadWaters:Show()
			specWarnDeadWaters:Play("watchstep")
			timerDeadWatersLaunch:Start()
			timerDeadWatersCD:Start()
		end
	elseif strfind(msg, L.EmoteBloodClots, 1, true) then
		if self:AntiSpam(10, "BloodClots") then
			specWarnBloodClots:Show()
			specWarnBloodClots:Play("watchstep")
			timerBloodClotsCD:Start()
		end
	end
end

-- Шепот босса при связке: «Ваша душа связана с |cffffd100Имя|r...».
function mod:CHAT_MSG_RAID_BOSS_WHISPER(msg)
	if strfind(msg, L.WhisperSoulLink, 1, true) then
		self:Unschedule(SoulLinkFallback)
		local partner = msg:match("|c%x%x%x%x%x%x%x%x(.-)|r") or L.PartnerUnknown
		specWarnSoulLink:Show(partner)
		specWarnSoulLink:Play("targetyou")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if strfind(msg, L.YellBurial, 1, true) then
		if self:AntiSpam(10, "Burial") then
			BurialStart(self)
		end
	elseif strfind(msg, L.YellBurialBroken, 1, true) then
		self:Unschedule(BurialEnd)
		BurialEnd(self)
	elseif strfind(msg, L.YellBurialWipe, 1, true) then
		self.vb.burialFailed = true
		self:Unschedule(BurialEnd)
		timerBurialFail:Stop()
	elseif strfind(msg, L.YellCorpseExplode, 1, true) then
		FinalStart(self, 4)
	end
end

function mod:UNIT_HEALTH(uId)
	if self:GetUnitCreatureId(uId) ~= 53000 then return end
	local maxHP = UnitHealthMax(uId)
	if not maxHP or maxHP == 0 then return end
	local hp = UnitHealth(uId) / maxHP * 100
	if self.vb.phase == 1 and not self.vb.warnedBurial and hp > 60 and hp <= 65 then
		self.vb.warnedBurial = true
		warnBurialSoon:Show()
	elseif self.vb.phase == 3 and not self.vb.warnedFinal and hp > 30 and hp <= 35 then
		self.vb.warnedFinal = true
		warnCorpseSoon:Show()
	end
end
