(*==============================================================================
	Name		: FB_Tank
	Brief		: Storage Tank With Methods and Properties
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Storage Tank With Methods and Properties

FUNCTION_BLOCK FB_Tank

VAR_INPUT
	
	i_rLevel	: REAL;	// Measured Level (0 - 100 %)
	
END_VAR

VAR_OUTPUT
	
	o_xHigh		: BOOL;	// Level Above the High Limit
	
END_VAR

VAR
	
	l_rCapacity		: REAL := 1000;	// Tank Capacity (l), Read and Written Through Capacity
	l_rHighLimit	: REAL := 90;	// High Limit (%), Read and Written Through HighLimit
	l_udiHighCount	: UDINT;		// Number of High Level Events
	l_rtHigh		: R_TRIG;		// High Level Edge
	
END_VAR


// --- Storage Tank With Methods and Properties ---

o_xHigh := i_rLevel >= l_rHighLimit;

l_rtHigh(
	CLK	:= o_xHigh);

IF l_rtHigh.Q THEN
	
	l_udiHighCount := l_udiHighCount + UDINT#1;
	
END_IF
