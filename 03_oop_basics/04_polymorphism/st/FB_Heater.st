(*******************************************************************************
* Name		: FB_Heater
* Project	: ST Design Patterns
* Brief		: Tank Heater With Water Interlock
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Tank Heater With Water Interlock

FUNCTION_BLOCK FB_Heater EXTENDS FB_Actuator

VAR_INPUT
	
	i_xWaterPresent	: BOOL;	// Heater Is Covered With Water
	
END_VAR

VAR_OUTPUT
	
	o_xContactor	: BOOL;	// Heater Contactor
	
END_VAR


// --- Drop Out If the Water Level Falls While Heating ---

IF NOT i_xWaterPresent THEN
	
	Deactivate();
	
END_IF
