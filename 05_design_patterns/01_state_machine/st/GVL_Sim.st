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
	
	// Simulation Switch and Plant Rates
	g_xEnable		: BOOL := TRUE;	// Plant Simulation Active (FALSE on Real Hardware)
	g_rFillRate		: REAL := 20.0;	// Level Rise With the Inlet Open (%/s)
	g_rDrainRate	: REAL := 30.0;	// Level Fall With the Drain Open (%/s)
	
	// Fault Injection
	g_xInjectNoInflow		: BOOL;	// Inlet Open, Level Does Not Rise
	g_xInjectDrainBlocked	: BOOL;	// Drain Open, Level Does Not Fall
	g_xInjectLevelSignalBad	: BOOL;	// LT101 Signal Out of Range
	
END_VAR
