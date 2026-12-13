(*==============================================================================
	Name		: FB_ProportionalStrategy
	Brief		: Proportional Control With Output Limits
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Proportional Control With Output Limits

FUNCTION_BLOCK FB_ProportionalStrategy IMPLEMENTS I_ControlStrategy

VAR_INPUT
	
	i_rGain	: REAL := 10;	// Output Percent Per Unit of Error
	
END_VAR


// --- The Behaviour Lives In the Calculate Method ---
