(*******************************************************************************
* Name		: GVL_Io
* Project	: ST Design Patterns
* Brief		: Field Signals of the Filling Station
* Version	: v1.0.0
* Date		: 2026-12-07
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Field Signals of the Filling Station

(*
	Safety and Fault Signals Read TRUE While Healthy (Broken Wire = Alarm)
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Process Inputs
	g_rLevel			: REAL;	// Tank T100 Level From LT101, Scaled (%)
	g_xPumpOverloadOk	: BOOL;	// Feed Pump P101 Overload Relay Not Tripped
	g_xFilterClean		: BOOL;	// Inlet Filter F101 Differential Pressure Normal
	g_rAirPressure		: REAL;	// Instrument Air Pressure From PT102 (bar)
	g_xEmergencyStopOk	: BOOL;	// Emergency Stop Not Pressed
	
	// Outputs
	g_xHorn	: BOOL;	// Alarm Horn
	
END_VAR
