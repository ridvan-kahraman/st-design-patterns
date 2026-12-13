(*==============================================================================
	Name		: Calculate
	Brief		: Output Proportional to the Error, Limited to 0 - 100 %
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Output Proportional to the Error, Limited to 0 - 100 %

METHOD Calculate : REAL

VAR_INPUT
	
	i_rSetpoint	: REAL;	// Setpoint
	i_rActual	: REAL;	// Actual Value
	
END_VAR


// --- Output Proportional to the Error, Limited to 0 - 100 % ---

Calculate := LIMIT(REAL#0.0, i_rGain * (i_rSetpoint - i_rActual), REAL#100.0);
