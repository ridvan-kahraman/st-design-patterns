(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Filling Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Filling Station

(*
	Safety Signals Are Wired Fail Safe: TRUE Means Healthy, A Broken Wire Reads As A Fault
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Process Inputs
	g_iLevelRaw				: INT;		// LT101 Level Transmitter, 0 - 27648
	g_xLevelBelowHighHigh	: BOOL;		// LSHH101 Float Switch, Independent; TRUE = Below High High
	g_xPumpOverloadOk		: BOOL;		// P101 Overload Relay; TRUE = Not Tripped
	g_xEmergencyStopOk		: BOOL;		// Emergency Stop Circuit; TRUE = Not Pressed
	
	// Valves and Pump
	g_xV101OpenSwitch	: BOOL;	// Inlet Valve V101 Open Switch
	g_xV101ClosedSwitch	: BOOL;	// Inlet Valve V101 Closed Switch
	g_xV101Coil			: BOOL;	// Inlet Valve V101 Coil
	g_xV102ClosedSwitch	: BOOL;	// Drain Valve V102 Closed Switch
	g_xV102Coil			: BOOL;	// Drain Valve V102 Coil
	g_rP101Speed		: REAL;	// Feed Pump P101 Speed Reference (%)
	
END_VAR
