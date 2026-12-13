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
	
	// Simulation Switch and Tank Model
	g_xEnable	: BOOL := TRUE;	// Plant Simulation Active (FALSE on Real Hardware)
	g_rAmbient	: REAL := 20.0;	// Ambient Temperature (Degrees C)
	g_rHeatGain	: REAL := 0.5;	// Temperature Rise Per Second Per % Heater Power
	g_rLossRate	: REAL := 0.5;	// Heat Loss Per Second Per Degree Above Ambient
	
	// Fault Injection
	g_xInjectSignalBad	: BOOL;	// TT101 Signal Out of Range
	g_xInjectHeaterLoss	: BOOL;	// Heater Power Has No Effect
	
END_VAR
