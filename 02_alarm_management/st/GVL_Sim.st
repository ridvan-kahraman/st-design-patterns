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
	g_xEnable	: BOOL := TRUE;	// Plant Simulation Active (FALSE on Real Hardware)
	
	// Simulated Process Values
	g_rLevel		: REAL := 50.0;	// Tank T100 Level (%)
	g_rAirPressure	: REAL := 6.0;	// Instrument Air Pressure (bar)
	
	// Fault Injection
	g_xInjectOverload		: BOOL;	// Trip the P101 Overload Relay
	g_xInjectFilterDirty	: BOOL;	// Open the F101 Differential Pressure Switch
	g_xInjectEmergencyStop	: BOOL;	// Press the Emergency Stop
	
END_VAR
