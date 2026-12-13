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
	
	// Simulation Switch and Liquid Model
	g_xEnable	: BOOL := TRUE;	// Plant Simulation Active (FALSE on Real Hardware)
	g_rAmbient	: REAL := 20.0;	// Liquid Temperature Without Heating (Degrees C)
	g_rHeatRate	: REAL := 10.0;	// Heating While Heater and Circulation Run (Degrees C Per Second)
	g_rCoolRate	: REAL := 0.5;	// Cooling Towards the Ambient (Degrees C Per Second)
	
	// Fault Injection
	g_xInjectHeaterBroken	: BOOL;	// Heater Has No Effect
	
END_VAR
