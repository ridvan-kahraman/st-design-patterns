(*==============================================================================
	Name		: FB_OnOffStrategy
	Brief		: On Off Control With Hysteresis
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// On Off Control With Hysteresis

FUNCTION_BLOCK FB_OnOffStrategy IMPLEMENTS I_ControlStrategy

VAR_INPUT
	
	i_rHysteresis	: REAL := 2;	// Switching Band Around the Setpoint
	
END_VAR

VAR
	
	l_xOn	: BOOL;	// Present Output State
	
END_VAR


// --- The Behaviour Lives In the Calculate Method ---
