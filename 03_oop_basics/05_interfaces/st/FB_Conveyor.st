(*==============================================================================
	Name		: FB_Conveyor
	Brief		: Bottle Conveyor
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-05
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Bottle Conveyor

FUNCTION_BLOCK FB_Conveyor IMPLEMENTS I_Device

VAR_OUTPUT
	
	o_xMotor	: BOOL;	// Conveyor Motor
	
END_VAR

VAR
	
	l_xRunning	: BOOL;	// Running State
	
END_VAR


// --- Bottle Conveyor ---

o_xMotor := l_xRunning;
