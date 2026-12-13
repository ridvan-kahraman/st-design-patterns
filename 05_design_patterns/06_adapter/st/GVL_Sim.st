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
	
	// Simulation Switch and Device Models
	g_xEnable			: BOOL := TRUE;		// Plant Simulation Active (FALSE on Real Hardware)
	g_tContactorDelay	: TIME := T#100MS;	// Contactor Feedback Delay
	g_rDriveRamp		: REAL := 250.0;	// Drive Ramp (0.1 Hz Per Second)
	
	// Fault Injection
	g_xInjectP101DriveFault		: BOOL;	// Drive Sets Its Fault Bit Until Reset With the Flag Off
	g_xInjectP101NotReady		: BOOL;	// Drive Clears Its Ready Bit
	g_xInjectM101NoFeedback		: BOOL;	// M101 Feedback Never Comes
	g_xInjectM101FeedbackStuck	: BOOL;	// M101 Feedback Always Active
	
END_VAR
