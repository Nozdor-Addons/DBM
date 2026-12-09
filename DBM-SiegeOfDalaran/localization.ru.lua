if GetLocale() ~= "ruRU" then return end

local L

-----------
--  Hogan  --
-----------
L = DBM:GetModLocalization("Hogan")

L:SetGeneralLocalization({
	name = "Вестник смерти Хоган"
})

L:SetWarningLocalization({
	WarnNodeKilled		= "Ритуальный узел уничтожен - осталось: %d",
	SpecWarnSoulLink	= "Ваша душа связана с >%s< - держитесь ближе 6 м!"
})

L:SetTimerLocalization({
	TimerBurialFail		= "Погребение: срок ритуала"
})

L:SetOptionLocalization({
	WarnNodeKilled		= "Объявлять уничтожение ритуальных узлов (сколько осталось)",
	SpecWarnSoulLink	= "Спецпредупреждение с именем напарника по $spell:87017",
	TimerBurialFail		= "Отсчет времени до конца ритуала $spell:87027 (36 с в 10 об., 40 с в 25 об.)"
})

L:SetMiscLocalization({
	EmoteBurial			= "Погребение Даларана",
	EmoteDeadWaters		= "Мертвые воды",
	EmoteBloodClots		= "Сгустки крови",
	WhisperSoulLink		= "Ваша душа связана с",
	YellBurial			= "Сеть Культа погребет Даларан",
	YellBurialBroken	= "Узлы разбиты",
	YellBurialWipe		= "Ритуал завершен",
	YellCorpseExplode	= "пусть горят",
	PartnerUnknown		= "напарником"
})

-------------
--  Malkren  --
-------------
L = DBM:GetModLocalization("Malkren")

L:SetGeneralLocalization({
	name = "Надзиратель Малкрен"
})

L:SetWarningLocalization({
	WarnSacrificeSoon		= "Скоро Жертвоприношение",
	WarnMageDied			= "Маг погиб, ритуал на следующем. Вторая смерть — Казнь Даларана!",
	WarnRitualBroken		= "Ритуал сорван: Малкрен оглушен на 3 сек.",
	WarnFinalSoon			= "Скоро Последнее Жертвоприношение",
	WarnPairedRunes			= "Парные руны",
	SpecWarnChainsBack		= "Пламенные цепи — удар за спину Малкрена!",
	SpecWarnSacrifice		= "Жертвоприношение! Разбейте Ритуальные цепи",
	SpecWarnMissileChains	= "Ритуальный снаряд на вас — встаньте у Ритуальных цепей!",
	SpecWarnPairedRune		= "%s — ваш напарник: %s",
	SpecWarnEntity			= "Стихийная сущность — убейте до конца Коллапса стихий!",
	SpecWarnFinalSacrifice	= "Последнее Жертвоприношение — убейте Малкрена за 45 сек.!"
})

L:SetTimerLocalization({
	TimerSacrifice			= "Гибель мага",
	TimerFinalSacrifice		= "Казнь Даларана",
	TimerPairedRunesCD		= "Парные руны",
	TimerRuneDetonate		= "Распад рун"
})

L:SetOptionLocalization({
	WarnSacrificeSoon		= "Предупреждать о скором Жертвоприношении (75% и 45%)",
	WarnMageDied			= "Предупреждать о гибели пленного мага",
	WarnRitualBroken		= "Объявлять срыв ритуала",
	WarnFinalSoon			= "Предупреждать о скором Последнем Жертвоприношении (25%)",
	WarnPairedRunes			= "Объявлять Парные руны",
	SpecWarnChainsBack		= "Спецпредупреждение о втором ударе Пламенных цепей (за спину)",
	SpecWarnSacrifice		= "Спецпредупреждение о начале Жертвоприношения",
	SpecWarnMissileChains	= "Спецпредупреждение, когда Ритуальный снаряд на вас во время Жертвоприношения",
	SpecWarnPairedRune		= "Спецпредупреждение о Парной руне на вас с именем напарника",
	SpecWarnEntity			= "Спецпредупреждение о Стихийной сущности",
	SpecWarnFinalSacrifice	= "Спецпредупреждение о Последнем Жертвоприношении",
	TimerSacrifice			= "Отсчет до гибели пленного мага",
	TimerFinalSacrifice		= "Отсчет до Казни Даларана (Последнее Жертвоприношение)",
	TimerPairedRunesCD		= "Отсчет до следующих Парных рун",
	TimerRuneDetonate		= "Отсчет до распада несоединенных Парных рун"
})

L:SetMiscLocalization({
	EmoteSoulWells			= "Колодцы душ",
	EmoteFinalSacrifice		= "Последнее Жертвоприношение"
})

---------------
--  Stoneroar  --
---------------
L = DBM:GetModLocalization("Stoneroar")

L:SetGeneralLocalization({
	name = "Камнерев Живая Земля"
})

L:SetWarningLocalization({
	WarnBarrierStun		= "Камнерев врезался в барьер - оглушен на 6 сек., получает больше урона",
	SpecWarnChargeYou	= "Разбег на вас! Встаньте у купола Кирин-Тора, уведите полосу от рейда",
	SpecWarnGrab		= "Схвачены: >%s< - бейте Камнерева, чтобы освободить",
	SpecWarnSpikeYou	= "Каменный шип под вами через 3 сек. - отнесите его на место и сойдите с круга",
	SpecWarnStomp		= "Тяжелая поступь - укройтесь за каменным шипом!",
	SpecWarnElectrified	= "Наэлектризованность - бегите к каменному шипу, отойдите от игроков"
})

L:SetTimerLocalization({
})

L:SetOptionLocalization({
	WarnBarrierStun		= "Объявлять, когда Камнерев врезается в барьер Кирин-Тора и оглушен",
	SpecWarnChargeYou	= "Спецпредупреждение, когда Неудержимый разбег нацелен на вас",
	SpecWarnGrab		= "Спецпредупреждение бить босса, когда Камнерев хватает игроков",
	SpecWarnSpikeYou	= "Спецпредупреждение, когда под вами вырастет Каменный шип",
	SpecWarnStomp		= "Спецпредупреждение укрыться за шипом от Тяжелой поступи",
	SpecWarnElectrified	= "Спецпредупреждение, когда на вас Наэлектризованность"
})

L:SetMiscLocalization({
	EmoteCharge	= "готовится к разбегу",
	EmoteToss	= "швыряет"
})

-----------
--  Daren  --
-----------
L = DBM:GetModLocalization("Daren")

L:SetGeneralLocalization({
	name = "Верховный сектант Дарен"
})

L:SetWarningLocalization({
	WarnRuneDropped				= "Некротическая руна на земле — подберите",
	SpecWarnUseRune				= "Истребление! Используйте Некротическую руну!",
	WarnAnnihilationInterrupted	= "Истребление сбито руной: %s",
	SpecWarnFrost				= "Омертвевшее обледенение — встаньте в Раскаленную землю!",
	SpecWarnMarkFire			= "Метка огня — в Раскаленную землю! Одна лужа на игрока",
	SpecWarnMarkIce				= "Метка льда — в Обледенелую землю! Одна лужа на игрока"
})

L:SetOptionLocalization({
	WarnRuneDropped				= "Объявлять, когда после взрыва печати на земле появляется Некротическая руна",
	SpecWarnUseRune				= "Спецпредупреждение носителю Некротической руны о начале Истребления",
	WarnAnnihilationInterrupted	= "Объявлять, кто сбил Истребление руной",
	SpecWarnFrost				= "Спецпредупреждение о касте Омертвевшего обледенения",
	SpecWarnMarkFire			= "Спецпредупреждение, когда на вас Метка огня (Тандем стихий)",
	SpecWarnMarkIce				= "Спецпредупреждение, когда на вас Метка льда (Тандем стихий)"
})

L:SetMiscLocalization({
	EmoteAnnihilation	= "Используйте Некротическую руну",
	EmoteCannonade		= "в четыре стороны полетят сферы",
	EmoteFrost			= "Укрыться можно только в Раскаленной земле",
	EmoteTandem			= "Метка огня укроется в Раскаленной земле"
})

--------------
--  Manabonk  --
--------------
L = DBM:GetModLocalization("Manabonk")

L:SetGeneralLocalization({
	name = "Минигоб Манабонк"
})

L:SetWarningLocalization({
	specWarnPolymorph		= "Полиморфия на вас - бегите к Руне обратного превращения!",
	specWarnIceWall			= "Ледяной заслон - убейте стража и пройдите в разрыв цепи!",
	specWarnManaBomb		= "Мана-бомба на вас - подойдите вплотную к союзнику, чтобы передать!",
	specWarnAbsoluteZero	= "Абсолютный ноль - встаньте на участок без льда!"
})

L:SetTimerLocalization({
	TimerTankMark			= "Метка на танке",
	TimerCollapse			= "Коллапс"
})

L:SetOptionLocalization({
	specWarnPolymorph		= "Спецпредупреждение, когда на вас Нестабильная полиморфия",
	specWarnIceWall			= "Спецпредупреждение о Ледяном заслоне",
	specWarnManaBomb		= "Спецпредупреждение, когда на вас Мана-бомба",
	specWarnAbsoluteZero	= "Спецпредупреждение об Абсолютном ноле",
	TimerTankMark			= "Отсчет времени до Резонирующей метки на танке",
	TimerCollapse			= "Отсчет времени до Коллапса (вайпа) в последней фазе"
})

L:SetMiscLocalization({
	EmoteCollapse			= "теряет контроль над тайной магией",
	EmoteAbsoluteZero		= "Ищите место, не покрытое льдом"
})
