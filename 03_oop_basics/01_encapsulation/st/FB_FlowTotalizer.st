(*==============================================================================
	Name		: FB_FlowTotalizer
	Brief		: Flow Totalizer With Private State
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Flow Totalizer With Private State

(*
	The Sums Live Only In Private Locals; the Outputs Are Copies Written at the End of Every Call
	An Outside Write to An Output Is Overwritten on the Next Call
*)

FUNCTION_BLOCK FB_FlowTotalizer

VAR_INPUT
	
	i_xEnable	: BOOL;	// Count While TRUE
	i_rFlowRate	: REAL;	// Flow Rate (l/min)
	i_xReset	: BOOL;	// Reset the Batch Volume
	
END_VAR

VAR_OUTPUT
	
	o_lrBatchVolume	: LREAL;	// Volume Since Last Reset (l), Copy of the Private Sum
	o_lrTotalVolume	: LREAL;	// Volume Since Start, Never Reset (l), Copy of the Private Sum
	
END_VAR

VAR
	
	l_lrBatchVolume	: LREAL;		// Private Batch Sum (l)
	l_lrTotalVolume	: LREAL;		// Private Total Sum (l)
	l_tLastCall		: TIME;			// System Time of the Previous Call
	l_tElapsed		: TIME;			// Time Since the Previous Call
	l_lrIncrement	: LREAL;		// Volume Added In This Call (l)
	l_xFirstCall	: BOOL := TRUE;	// No Previous Call Yet
	
END_VAR


// --- The Caller Only Sees Inputs and Outputs; Timing and Sums Stay Inside ---

l_tElapsed	:= TIME() - l_tLastCall;
l_tLastCall	:= TIME();

IF l_xFirstCall THEN
	
	l_tElapsed		:= T#0MS;
	l_xFirstCall	:= FALSE;
	
END_IF

// LREAL Sums: A REAL Total Stops Growing Once the Increment Falls Below Its Resolution
IF i_xEnable AND (i_rFlowRate > REAL#0.0) THEN
	
	l_lrIncrement	:= REAL_TO_LREAL(i_rFlowRate) * TIME_TO_LREAL(l_tElapsed) / LREAL#60000.0;
	l_lrBatchVolume	:= l_lrBatchVolume + l_lrIncrement;
	l_lrTotalVolume	:= l_lrTotalVolume + l_lrIncrement;
	
END_IF

IF i_xReset THEN
	
	l_lrBatchVolume := LREAL#0.0;
	
END_IF



// --- Outputs Are Copies of the Private Sums ---

o_lrBatchVolume	:= l_lrBatchVolume;
o_lrTotalVolume	:= l_lrTotalVolume;
