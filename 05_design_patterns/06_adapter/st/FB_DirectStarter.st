(*==============================================================================
	Name		: FB_DirectStarter
	Brief		: Fixed Speed Motor With Contactor
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fixed Speed Motor With Contactor

(*
	Safe State on Fault: Contactor Off; Start Is Refused While the Fault Lasts
	Reset Clears the Fault Only While the Feedback Agrees With the Contactor
*)

FUNCTION_BLOCK FB_DirectStarter IMPLEMENTS I_Motor

VAR_INPUT
	
	i_xFeedback		: BOOL;			// Contactor Auxiliary Contact
	i_tFeedbackTime	: TIME := T#1S;	// Max Time Feedback May Differ From the Contactor
	
END_VAR

VAR_OUTPUT
	
	o_xContactor		: BOOL;	// Contactor Coil
	o_xFeedbackMissing	: BOOL;	// Contactor Closed, Feedback Did Not Come
	o_xFeedbackStuck	: BOOL;	// Contactor Off, Feedback Stayed Active
	
END_VAR

VAR
	
	l_tonMismatch	: TON;	// Feedback Differs From the Contactor
	
END_VAR


// --- Feedback Supervision ---

l_tonMismatch(
	IN	:= o_xContactor <> i_xFeedback,
	PT	:= i_tFeedbackTime);

IF l_tonMismatch.Q THEN
	
	IF o_xContactor THEN
		
		o_xFeedbackMissing := TRUE;
		
	ELSE
		
		o_xFeedbackStuck := TRUE;
		
	END_IF
	
END_IF

IF o_xFeedbackMissing OR o_xFeedbackStuck THEN
	
	o_xContactor := FALSE;
	
END_IF
