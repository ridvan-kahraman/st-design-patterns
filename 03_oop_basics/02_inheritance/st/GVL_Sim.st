(*==============================================================================
	Name		: GVL_Sim
	Brief		: Plant Simulation Switch and Fault Injection
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation Switch and Fault Injection

(*
	Read Only by PRG_Plant; Control Code Never Reads This List
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Simulation Switch
	g_xEnable			: BOOL := TRUE;		// Plant Simulation Active (FALSE on Real Hardware)
	g_tContactorDelay	: TIME := T#100MS;	// Contactor Feedback Delay
	
	// Fault Injection
	g_xInjectP101NoFeedback		: BOOL;	// P101 Feedback Never Comes
	g_xInjectP101FeedbackStuck	: BOOL;	// P101 Feedback Always Active
	g_xInjectM201NoFeedback		: BOOL;	// M201 Feedback Never Comes
	g_xInjectM201FeedbackStuck	: BOOL;	// M201 Feedback Always Active
	g_xInjectDryRun				: BOOL;	// Suction Tank T101 Below the Dry Run Level
	
END_VAR
