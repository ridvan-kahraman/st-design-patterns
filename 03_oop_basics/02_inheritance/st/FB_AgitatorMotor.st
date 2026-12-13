(*==============================================================================
	Name		: FB_AgitatorMotor
	Brief		: Agitator Motor With Maximum Run Time
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Agitator Motor With Maximum Run Time

FUNCTION_BLOCK FB_AgitatorMotor EXTENDS FB_Motor

VAR_INPUT
	
	i_tMaxRunTime	: TIME := T#10S;	// Agitator Stops After This Time
	
END_VAR

VAR_OUTPUT
	
	o_xTimeElapsed	: BOOL;				// Stopped by the Run Time Limit
	
END_VAR

VAR
	
	l_tonRunTime	: TON;				// Run Time Limit
	
END_VAR


// --- Agitator Motor With Maximum Run Time ---

SUPER^();

// Added Behaviour: Stop After the Maximum Run Time
l_tonRunTime(
	IN	:= o_xRun,
	PT	:= i_tMaxRunTime);

IF l_tonRunTime.Q THEN
	
	o_xRun			:= FALSE;
	o_xTimeElapsed	:= TRUE;
	
ELSIF l_rtStart.Q THEN
	
	o_xTimeElapsed	:= FALSE;
	
END_IF
