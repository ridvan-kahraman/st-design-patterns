(*==============================================================================
	Name		: FB_Ramp
	Brief		: Time Based Setpoint Ramp With Separate Up and Down Rates
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Time Based Setpoint Ramp With Separate Up and Down Rates

FUNCTION_BLOCK FB_Ramp

VAR_INPUT
	
	i_xEnable		: BOOL;			// Ramp Active, FALSE Ramps Down to Zero
	i_rTarget		: REAL;			// Target Value
	i_rRateUp		: REAL := 10;	// Rise Rate (Units Per Second)
	i_rRateDown		: REAL := 20;	// Fall Rate (Units Per Second)
	
END_VAR

VAR_OUTPUT
	
	o_rOutput		: REAL;	// Ramped Value
	o_xAtTarget		: BOOL;	// Output Reached the Target
	
END_VAR

VAR
	
	l_tLastCall		: TIME;			// Time of the Previous Call
	l_rDeltaSeconds	: REAL;			// Seconds Since the Previous Call
	l_rGoal			: REAL;			// Target After Enable Check
	l_rStep			: REAL;			// Allowed Change This Call
	l_xFirstCall	: BOOL := TRUE;	// No Previous Call Time Yet
	
END_VAR


// --- Real Elapsed Time Makes the Rate Independent of the Task Cycle ---

IF l_xFirstCall THEN
	
	l_rDeltaSeconds	:= 0;
	l_xFirstCall	:= FALSE;
	
ELSE
	
	l_rDeltaSeconds := TIME_TO_REAL(TIME() - l_tLastCall) / REAL#1000.0;
	
END_IF

l_tLastCall := TIME();

IF i_xEnable THEN
	
	l_rGoal := i_rTarget;
	
ELSE
	
	l_rGoal := 0;
	
END_IF

IF o_rOutput < l_rGoal THEN
	
	l_rStep		:= ABS(i_rRateUp) * l_rDeltaSeconds;
	o_rOutput	:= MIN(o_rOutput + l_rStep, l_rGoal);
	
ELSIF o_rOutput > l_rGoal THEN
	
	l_rStep		:= ABS(i_rRateDown) * l_rDeltaSeconds;
	o_rOutput	:= MAX(o_rOutput - l_rStep, l_rGoal);
	
END_IF

o_xAtTarget := o_rOutput = l_rGoal;
