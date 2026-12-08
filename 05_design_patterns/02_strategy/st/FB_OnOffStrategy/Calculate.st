(*******************************************************************************
* Name		: Calculate
* Project	: ST Design Patterns
* Brief		: Full Output Below the Band, Zero Above It
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Full Output Below the Band, Zero Above It

METHOD Calculate : REAL

VAR_INPUT
	
	i_rSetpoint	: REAL;	// Setpoint
	i_rActual	: REAL;	// Actual Value
	
END_VAR


// --- Full Output Below the Band, Zero Above It ---

IF i_rActual < i_rSetpoint - i_rHysteresis / REAL#2.0 THEN
	
	l_xOn := TRUE;
	
ELSIF i_rActual > i_rSetpoint + i_rHysteresis / REAL#2.0 THEN
	
	l_xOn := FALSE;
	
END_IF

IF l_xOn THEN
	
	Calculate := 100;
	
ELSE
	
	Calculate := 0;
	
END_IF
