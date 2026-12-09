local L

-----------
--  Hogan  --
-----------
L = DBM:GetModLocalization("Hogan")

L:SetGeneralLocalization({
	name = "Death Herald Hogan"
})

L:SetWarningLocalization({
	WarnNodeKilled		= "Ritual Node destroyed - %d left",
	SpecWarnSoulLink	= "Your soul is linked to >%s< - stay within 6 yd!"
})

L:SetTimerLocalization({
	TimerBurialFail		= "Burial: ritual completes"
})

L:SetOptionLocalization({
	WarnNodeKilled		= "Announce Ritual Node kills (nodes left)",
	SpecWarnSoulLink	= "Show special warning with your $spell:87017 partner's name",
	TimerBurialFail		= "Show timer until the $spell:87027 ritual completes (36 s in 10-man, 40 s in 25-man)"
})

L:SetMiscLocalization({
	EmoteBurial			= "Burial of Dalaran",
	EmoteDeadWaters		= "Dead Waters",
	EmoteBloodClots		= "Blood Clots",
	WhisperSoulLink		= "Your soul is linked to",
	YellBurial			= "The Cult's web will bury Dalaran",
	YellBurialBroken	= "The nodes are broken",
	YellBurialWipe		= "The ritual is complete",
	YellCorpseExplode	= "then let them burn",
	PartnerUnknown		= "your partner"
})

-------------
--  Malkren  --
-------------
L = DBM:GetModLocalization("Malkren")

L:SetGeneralLocalization({
	name = "Overseer Malkren"
})

L:SetWarningLocalization({
	WarnSacrificeSoon		= "Sacrifice soon",
	WarnMageDied			= "Mage died, the ritual moves to the next one. A second death means Execution of Dalaran!",
	WarnRitualBroken		= "Ritual broken: Malkren stunned for 3 sec",
	WarnFinalSoon			= "Final Sacrifice soon",
	WarnPairedRunes			= "Paired Runes",
	SpecWarnChainsBack		= "Flame Chains - strike behind Malkren!",
	SpecWarnSacrifice		= "Sacrifice! Break the Ritual Chains",
	SpecWarnMissileChains	= "Ritual Missile on you - stand at the Ritual Chains!",
	SpecWarnPairedRune		= "%s - your partner: %s",
	SpecWarnEntity			= "Elemental Essence - kill it before Elemental Collapse!",
	SpecWarnFinalSacrifice	= "Final Sacrifice - kill Malkren within 45 sec!"
})

L:SetTimerLocalization({
	TimerSacrifice			= "Mage dies",
	TimerFinalSacrifice		= "Execution of Dalaran",
	TimerPairedRunesCD		= "Paired Runes",
	TimerRuneDetonate		= "Runes detonate"
})

L:SetOptionLocalization({
	WarnSacrificeSoon		= "Show pre-warning for Sacrifice (75% and 45%)",
	WarnMageDied			= "Announce captive mage death",
	WarnRitualBroken		= "Announce broken ritual",
	WarnFinalSoon			= "Show pre-warning for Final Sacrifice (25%)",
	WarnPairedRunes			= "Announce Paired Runes",
	SpecWarnChainsBack		= "Show special warning for the second Flame Chains strike (behind)",
	SpecWarnSacrifice		= "Show special warning when Sacrifice begins",
	SpecWarnMissileChains	= "Show special warning when Ritual Missile is on you during Sacrifice",
	SpecWarnPairedRune		= "Show special warning for your Paired Rune with partner name",
	SpecWarnEntity			= "Show special warning for Elemental Essence",
	SpecWarnFinalSacrifice	= "Show special warning for Final Sacrifice",
	TimerSacrifice			= "Show timer until the captive mage dies",
	TimerFinalSacrifice		= "Show timer until Execution of Dalaran (Final Sacrifice)",
	TimerPairedRunesCD		= "Show timer for next Paired Runes",
	TimerRuneDetonate		= "Show timer until unlinked Paired Runes detonate"
})

L:SetMiscLocalization({
	EmoteSoulWells			= "Soul Wells",
	EmoteFinalSacrifice		= "Final Sacrifice"
})

---------------
--  Stoneroar  --
---------------
L = DBM:GetModLocalization("Stoneroar")

L:SetGeneralLocalization({
	name = "Stoneroar the Living Earth"
})

L:SetWarningLocalization({
	WarnBarrierStun		= "Stoneroar crashed into a barrier - stunned for 6 sec, takes increased damage",
	SpecWarnChargeYou	= "Charge on you! Stand in front of a Kirin Tor dome, keep the path away from the raid",
	SpecWarnGrab		= "Grabbed: >%s< - damage Stoneroar to free them",
	SpecWarnSpikeYou	= "Stone Spike under you in 3 sec - place it and step off the circle",
	SpecWarnStomp		= "Heavy Tread - take cover behind a stone spike!",
	SpecWarnElectrified	= "Electrified - run to a stone spike, stay away from players"
})

L:SetTimerLocalization({
})

L:SetOptionLocalization({
	WarnBarrierStun		= "Announce when Stoneroar crashes into a Kirin Tor barrier and is stunned",
	SpecWarnChargeYou	= "Show special warning when Unstoppable Charge targets you",
	SpecWarnGrab		= "Show special warning to damage the boss when Stoneroar grabs players",
	SpecWarnSpikeYou	= "Show special warning when a Stone Spike will rise under you",
	SpecWarnStomp		= "Show special warning to take cover from Heavy Tread",
	SpecWarnElectrified	= "Show special warning when you are Electrified"
})

L:SetMiscLocalization({
	EmoteCharge	= "prepares to charge at",
	EmoteToss	= "hurls"
})

-----------
--  Daren  --
-----------
L = DBM:GetModLocalization("Daren")

L:SetGeneralLocalization({
	name = "High Cultist Daren"
})

L:SetWarningLocalization({
	WarnRuneDropped				= "Necrotic Rune on the ground - pick it up",
	SpecWarnUseRune				= "Annihilation! Use the Necrotic Rune!",
	WarnAnnihilationInterrupted	= "Annihilation interrupted by rune: %s",
	SpecWarnFrost				= "Deathly Glaciation - stand in Scorched Earth!",
	SpecWarnMarkFire			= "Mark of Fire - get into Scorched Earth! One pool per player",
	SpecWarnMarkIce				= "Mark of Ice - get into Frozen Earth! One pool per player"
})

L:SetOptionLocalization({
	WarnRuneDropped				= "Announce when a Necrotic Rune drops after a seal explodes",
	SpecWarnUseRune				= "Show special warning to the Necrotic Rune carrier when Annihilation begins",
	WarnAnnihilationInterrupted	= "Announce who interrupted Annihilation with the rune",
	SpecWarnFrost				= "Show special warning for Deathly Glaciation cast",
	SpecWarnMarkFire			= "Show special warning when you have Mark of Fire (Elemental Tandem)",
	SpecWarnMarkIce				= "Show special warning when you have Mark of Ice (Elemental Tandem)"
})

L:SetMiscLocalization({
	EmoteAnnihilation	= "Use the Necrotic Rune",
	EmoteCannonade		= "orbs will fly out in four directions",
	EmoteFrost			= "The only shelter is Scorched Earth",
	EmoteTandem			= "Mark of Fire takes shelter in Scorched Earth"
})

--------------
--  Manabonk  --
--------------
L = DBM:GetModLocalization("Manabonk")

L:SetGeneralLocalization({
	name = "Minigob Manabonk"
})

L:SetWarningLocalization({
	specWarnPolymorph		= "Polymorph on you - run to a Reversal Rune!",
	specWarnIceWall			= "Ice Barrier - kill a guardian and go through the broken chain!",
	specWarnManaBomb		= "Mana Bomb on you - move next to an ally to pass it!",
	specWarnAbsoluteZero	= "Absolute Zero - stand on a spot without ice!"
})

L:SetTimerLocalization({
	TimerTankMark			= "Tank mark",
	TimerCollapse			= "Collapse"
})

L:SetOptionLocalization({
	specWarnPolymorph		= "Show special warning when you are affected by Unstable Polymorph",
	specWarnIceWall			= "Show special warning for Ice Barrier",
	specWarnManaBomb		= "Show special warning when you carry the Mana Bomb",
	specWarnAbsoluteZero	= "Show special warning for Absolute Zero",
	TimerTankMark			= "Show timer for Resonating Mark on the tank",
	TimerCollapse			= "Show timer until the Collapse (wipe) in the final phase"
})

L:SetMiscLocalization({
	EmoteCollapse			= "loses control of the arcane",
	EmoteAbsoluteZero		= "Find a spot not covered in ice"
})
