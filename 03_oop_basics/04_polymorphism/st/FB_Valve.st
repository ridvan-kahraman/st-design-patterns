(*******************************************************************************
* Name		: FB_Valve
* Project	: ST Design Patterns
* Brief		: On Off Valve
* Version	: v1.0.0
* Date		: 2026-12-05
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// On Off Valve

FUNCTION_BLOCK FB_Valve EXTENDS FB_Actuator

VAR_OUTPUT
	
	o_xOpenCoil	: BOOL;	// Solenoid Coil Output
	
END_VAR

