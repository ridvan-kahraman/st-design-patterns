(*==============================================================================
	Name		: FB_TemperatureController
	Brief		: Controller That Delegates the Algorithm to A Strategy
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Controller That Delegates the Algorithm to A Strategy

(*
	Safe State: Heater Power 0
	A Fault Latches: the Heater Stays Off Until A Reset Edge While A Strategy Is Assigned and the Signal Is Good
	The First Fault Stays In o_eFault Until That Reset
*)

FUNCTION_BLOCK FB_TemperatureController

VAR_INPUT
	
	i_itfStrategy	: I_ControlStrategy;	// Algorithm to Use
	i_rSetpoint		: REAL;					// Temperature Setpoint (Degrees C)
	i_rActual		: REAL;					// Measured Temperature (Degrees C)
	i_xSignalOk		: BOOL;					// Temperature Signal In Range
	i_xReset		: BOOL;					// Reset the Fault (Rising Edge)
	
END_VAR

VAR_OUTPUT
	
	o_rHeaterPower	: REAL;					// Heater Power (%)
	o_eFault		: EN_ControllerFault;	// Latched Fault
	
END_VAR

VAR
	
	l_rtReset	: R_TRIG;				// Reset Edge
	l_eCause	: EN_ControllerFault;	// Fault Cause Present This Cycle
	
END_VAR


// --- Fault Cause, Latch and Reset ---

l_rtReset(
	CLK	:= i_xReset);

IF i_itfStrategy = UDINT#0 THEN
	
	l_eCause := EN_ControllerFault.NoStrategy;
	
ELSIF NOT i_xSignalOk THEN
	
	l_eCause := EN_ControllerFault.SignalBad;
	
ELSE
	
	l_eCause := EN_ControllerFault.None;
	
END_IF

IF		(o_eFault = EN_ControllerFault.None)	AND
		(l_eCause <> EN_ControllerFault.None)	THEN
	
	o_eFault := l_eCause;
	
ELSIF l_rtReset.Q AND (l_eCause = EN_ControllerFault.None) THEN
	
	o_eFault := EN_ControllerFault.None;
	
END_IF



// --- The Controller Does Not Know Which Algorithm It Runs ---

IF o_eFault <> EN_ControllerFault.None THEN
	
	o_rHeaterPower := 0;
	
ELSE
	
	o_rHeaterPower := i_itfStrategy.Calculate(
		i_rSetpoint	:= i_rSetpoint,
		i_rActual	:= i_rActual);
	
END_IF
