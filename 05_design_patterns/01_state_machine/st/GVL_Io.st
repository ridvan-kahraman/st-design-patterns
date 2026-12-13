(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of Tank T100
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of Tank T100

(*
	The Level Signal State Reads TRUE While Healthy (Broken Wire = Fault)
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Inputs
	g_rLevel			: REAL;	// LT101 Tank Level (%), Already Scaled
	g_xLevelSignalOk	: BOOL;	// LT101 Signal In Range
	
	// Outputs
	g_xInletValve	: BOOL;	// V101 Inlet Valve Coil, Off = Closed
	g_xDrainValve	: BOOL;	// V102 Drain Valve Coil, Off = Closed
	
END_VAR
