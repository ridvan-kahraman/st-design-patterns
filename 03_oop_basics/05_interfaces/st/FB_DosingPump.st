(*==============================================================================
	Name		: FB_DosingPump
	Brief		: Dosing Pump With Fixed Stroke Rate
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-05
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Dosing Pump With Fixed Stroke Rate

FUNCTION_BLOCK FB_DosingPump IMPLEMENTS I_Device

VAR_INPUT
	
	i_rStrokesPerMinute	: REAL := 60;	// Stroke Rate When Running
	
END_VAR

VAR_OUTPUT
	
	o_rStrokeRate		: REAL;			// Stroke Rate Output
	
END_VAR

VAR
	
	l_xRunning			: BOOL;			// Running State
	
END_VAR


// --- Dosing Pump With Fixed Stroke Rate ---

IF l_xRunning THEN
	
	o_rStrokeRate := i_rStrokesPerMinute;
	
ELSE
	
	o_rStrokeRate := 0;
	
END_IF
