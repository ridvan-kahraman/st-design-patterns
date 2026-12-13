(*==============================================================================
	Name		: FB_AnalogInput
	Brief		: Analog Input With Scaling, Signal Check and Fault Code
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Analog Input With Scaling, Signal Check and Fault Code

(*
	Safe Value on Fault: o_rValue Keeps the Last Good Value
	Faults Do Not Latch Here; the Alarm Manager Latches Them
*)

FUNCTION_BLOCK FB_AnalogInput

VAR_INPUT
	
	i_iRaw		: INT;				// Raw Value From the Input Card
	i_iRawMin	: INT := 0;			// Raw Value at Range Low
	i_iRawMax	: INT := 27648;		// Raw Value at Range High
	i_rEuMin	: REAL := 0.0;		// Engineering Value at Range Low
	i_rEuMax	: REAL := 100.0;	// Engineering Value at Range High
	
END_VAR

VAR_OUTPUT
	
	o_rValue	: REAL;				// Validated Value (Last Good Value on Fault)
	o_xSignalOk	: BOOL;				// Signal In Range With A Valid Scaling Range
	o_eFault	: EN_AnalogFault;	// Active Fault
	
END_VAR

VAR
	
	l_rScaled		: REAL;	// Scaled Value of This Call
	l_xCfgValid		: BOOL;	// Raw Range Valid
	l_xUnderRange	: BOOL;	// Raw Value Below Range Low
	l_xOverRange	: BOOL;	// Raw Value Above Range High
	
END_VAR


// --- Scaling ---

l_rScaled := FN_ScaleAnalog(
	i_iRaw			:= i_iRaw,
	i_iRawMin		:= i_iRawMin,
	i_iRawMax		:= i_iRawMax,
	i_rEuMin		:= i_rEuMin,
	i_rEuMax		:= i_rEuMax,
	o_xCfgValid		=> l_xCfgValid,
	o_xUnderRange	=> l_xUnderRange,
	o_xOverRange	=> l_xOverRange);



// --- Fault Code, Most Fundamental Fault First ---

IF NOT l_xCfgValid THEN
	
	o_eFault := EN_AnalogFault.InvalidRange;
	
ELSIF l_xUnderRange THEN
	
	o_eFault := EN_AnalogFault.UnderRange;
	
ELSIF l_xOverRange THEN
	
	o_eFault := EN_AnalogFault.OverRange;
	
ELSE
	
	o_eFault := EN_AnalogFault.None;
	
END_IF



// --- Validated Value ---

o_xSignalOk := o_eFault = EN_AnalogFault.None;

// Keep the Last Good Value While the Signal Is Bad
IF o_xSignalOk THEN
	
	o_rValue := l_rScaled;
	
END_IF
