(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Feed Pump and the Agitator
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Feed Pump and the Agitator

(*
	The Dry Run Switch Reads TRUE While Healthy (Broken Wire = Pump Stops)
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Feed Pump P101
	g_xP101Contactor	: BOOL;	// Feed Pump P101 Contactor Coil
	g_xP101Feedback		: BOOL;	// Feed Pump P101 Contactor Auxiliary Contact
	g_rP101Speed		: REAL;	// Feed Pump P101 Speed Reference (0 - 100 %)
	g_xT101AboveDryRun	: BOOL;	// Suction Tank T101 Above the Dry Run Level (LSL101)
	
	// Agitator M201
	g_xM201Contactor	: BOOL;	// Agitator M201 Contactor Coil
	g_xM201Feedback		: BOOL;	// Agitator M201 Contactor Auxiliary Contact
	
END_VAR
