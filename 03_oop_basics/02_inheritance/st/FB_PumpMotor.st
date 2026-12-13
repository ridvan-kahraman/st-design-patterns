(*==============================================================================
	Name		: FB_PumpMotor
	Brief		: Pump Motor With Speed and Dry Run Protection
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Pump Motor With Speed and Dry Run Protection

(*
	Dry Run Stop: the Pump Stops While the Suction Tank Is Below the Dry Run Level; A New Start Is Needed
*)

FUNCTION_BLOCK FB_PumpMotor EXTENDS FB_Motor

VAR_INPUT
	
	i_rSpeedSetpoint	: REAL;	// Speed Setpoint (0 - 100 %)
	i_xLevelOk			: BOOL;	// Suction Tank Level Above Dry Run Limit, Pump May Run
	
END_VAR

VAR_OUTPUT
	
	o_rSpeedReference	: REAL;	// Speed Reference to the Drive (0 - 100 %)
	o_xDryRunStop		: BOOL;	// Stopped by the Dry Run Protection, Cleared by the Next Start
	
END_VAR


// --- Everything From FB_Motor Runs First ---

SUPER^();

// Added Behaviour: Dry Run Protection and Speed Reference
IF l_rtStart.Q THEN
	
	o_xDryRunStop := FALSE;
	
END_IF

IF o_xRun AND NOT i_xLevelOk THEN
	
	o_xRun			:= FALSE;
	o_xDryRunStop	:= TRUE;
	
END_IF

IF o_xRun THEN
	
	o_rSpeedReference := LIMIT(REAL#0.0, i_rSpeedSetpoint, REAL#100.0);
	
ELSE
	
	o_rSpeedReference := REAL#0.0;
	
END_IF
