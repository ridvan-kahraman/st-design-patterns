(*==============================================================================
	Name		: FB_Pump
	Brief		: Speed Controlled Pump
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Speed Controlled Pump

FUNCTION_BLOCK FB_Pump EXTENDS FB_Actuator

VAR_INPUT
	
	i_rSpeed	: REAL := 80;	// Speed When Active (%)
	
END_VAR

VAR_OUTPUT
	
	o_rSpeedReference	: REAL;	// Speed Reference to the Drive (%)
	
END_VAR

