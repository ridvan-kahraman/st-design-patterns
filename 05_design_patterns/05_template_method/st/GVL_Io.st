(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Tank and Line Cleaners
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Tank and Line Cleaners

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Tank T100 Cleaner
	g_xT100WaterValve		: BOOL;	// Water to the Spray Ball, Off = Closed
	g_xT100DetergentPump	: BOOL;	// Detergent Dosing Pump, Off = Stopped
	g_xT100DrainValve		: BOOL;	// Tank Drain, Off = Closed
	
	// Fill Line Cleaner
	g_xLineCirculationPump	: BOOL;	// Circulation Pump, Off = Stopped
	g_xLineHeater			: BOOL;	// Liquid Heater, Off = No Heat
	g_xLineFlushValve		: BOOL;	// Fresh Water Flush, Off = Closed
	g_rLineLiquidTemp		: REAL;	// TT201 Cleaning Liquid Temperature (Degrees C)
	
END_VAR
