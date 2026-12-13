(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Tank T100 Heater
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Tank T100 Heater

(*
	The Temperature Signal State Reads TRUE While Healthy (Broken Wire = Heater Off)
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Inputs
	g_rTankTemp		: REAL;	// TT101 Tank Temperature (Degrees C), Already Scaled
	g_xTankTempOk	: BOOL;	// TT101 Signal In Range
	
	// Outputs
	g_rHeaterPower	: REAL;	// E101 Heater Power (0 - 100 %), 0 = Off
	
END_VAR
