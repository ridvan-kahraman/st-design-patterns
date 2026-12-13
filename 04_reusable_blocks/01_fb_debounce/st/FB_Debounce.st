(*==============================================================================
	Name		: FB_Debounce
	Brief		: Digital Input Filter With Separate on and Off Delays
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Digital Input Filter With Separate on and Off Delays

FUNCTION_BLOCK FB_Debounce

VAR_INPUT
	
	i_xRaw		: BOOL;				// Raw Input Signal
	i_tOnDelay	: TIME := T#50MS;	// Time the Input Must Stay TRUE
	i_tOffDelay	: TIME := T#50MS;	// Time the Input Must Stay FALSE
	
END_VAR

VAR_OUTPUT
	
	o_xOut			: BOOL;		// Filtered Signal
	o_udiBounces	: UDINT;	// Raw Changes That Were Filtered Out
	
END_VAR

VAR
	
	l_tonOn		: TON;	// On Delay
	l_tonOff	: TON;	// Off Delay
	l_xLastRaw	: BOOL;	// Raw Input of the Previous Cycle
	
END_VAR


// --- Digital Input Filter With Separate on and Off Delays ---

l_tonOn(
	IN	:= i_xRaw AND NOT o_xOut,
	PT	:= i_tOnDelay);

l_tonOff(
	IN	:= NOT i_xRaw AND o_xOut,
	PT	:= i_tOffDelay);

// Count A Raw Change That Did Not Survive Its Delay
IF (i_xRaw <> l_xLastRaw) AND (i_xRaw = o_xOut) THEN
	
	o_udiBounces := o_udiBounces + UDINT#1;
	
END_IF

IF l_tonOn.Q THEN
	
	o_xOut := TRUE;
	
ELSIF l_tonOff.Q THEN
	
	o_xOut := FALSE;
	
END_IF

l_xLastRaw := i_xRaw;
