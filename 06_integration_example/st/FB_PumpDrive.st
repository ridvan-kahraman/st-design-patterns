(*==============================================================================
	Name		: FB_PumpDrive
	Brief		: Pump With Speed Ramp, Overload Supervision and Hard Stop
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Pump With Speed Ramp, Overload Supervision and Hard Stop

(*
	Safe State: Speed Reference 0 at Once (Hard Stop), Held at 0 Until the Ramp Is Also at 0
	A Fault Or i_xHardStop Causes the Hard Stop; A Normal Stop Ramps Down
	Reset: Rising Edge Only, Clears the Fault Only When Its Cause Is Gone
*)

FUNCTION_BLOCK FB_PumpDrive

VAR_INPUT
	
	i_xRun			: BOOL;			// Run Command
	i_rSpeed		: REAL;			// Speed Setpoint (%)
	i_xOverloadOk	: BOOL;			// Overload Relay Not Tripped
	i_xHardStop		: BOOL;			// Stop at Once Without Ramp
	i_xReset		: BOOL;			// Fault Reset (Rising Edge)
	i_stSetup		: ST_PumpSetup;	// Ramp Rates
	
END_VAR

VAR_OUTPUT
	
	o_rSpeed	: REAL;			// Speed Reference to the Drive (%)
	o_xStopped	: BOOL;			// Ramp at Zero, Pump Stopped
	o_eFault	: EN_PumpFault;	// Active Fault
	
END_VAR

VAR
	
	l_fbRamp		: FB_Ramp;	// Speed Ramp
	l_rtReset		: R_TRIG;	// Reset Edge
	l_xSetupValid	: BOOL;		// Ramp Rates Above Zero
	l_xLockout		: BOOL;		// Reference Held at Zero After A Hard Stop
	
END_VAR


// --- Faults ---

l_xSetupValid := (i_stSetup.rRateUp > REAL#0.0) AND (i_stSetup.rRateDown > REAL#0.0);

// Fault Code, Most Fundamental Fault First; A Fault Stays Until Reset
IF NOT l_xSetupValid THEN
	
	o_eFault := EN_PumpFault.InvalidSetup;
	
ELSIF NOT i_xOverloadOk THEN
	
	o_eFault := EN_PumpFault.Overload;
	
END_IF

// Reset on the Rising Edge, Only When the Cause Is Gone
l_rtReset(
	CLK	:= i_xReset);

IF	l_rtReset.Q		AND
	l_xSetupValid	AND
	i_xOverloadOk	THEN
	
	o_eFault := EN_PumpFault.None;
	
END_IF



// --- Speed Reference ---

l_fbRamp(
	i_xEnable	:= i_xRun AND (o_eFault = EN_PumpFault.None) AND NOT i_xHardStop,
	i_rTarget	:= LIMIT(REAL#0.0, i_rSpeed, REAL#100.0),
	i_rRateUp	:= i_stSetup.rRateUp,
	i_rRateDown	:= i_stSetup.rRateDown);

// A Fault Or A Hard Stop Drops the Reference at Once; It Stays at 0 Until the Ramp Is Also at 0
IF (o_eFault <> EN_PumpFault.None) OR i_xHardStop THEN
	
	l_xLockout := TRUE;
	
ELSIF l_fbRamp.o_rOutput <= REAL#0.0 THEN
	
	l_xLockout := FALSE;
	
END_IF

o_xStopped := l_fbRamp.o_rOutput <= REAL#0.0;

IF l_xLockout THEN
	
	o_rSpeed := REAL#0.0;
	
ELSE
	
	o_rSpeed := l_fbRamp.o_rOutput;
	
END_IF
