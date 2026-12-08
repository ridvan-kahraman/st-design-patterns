(*******************************************************************************
* Name		: Reset
* Project	: ST Design Patterns
* Brief		: Clear the Fault While the Feedback Agrees With the Contactor
* Version	: v1.0.0
* Date		: 2026-12-07
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Clear the Fault While the Feedback Agrees With the Contactor

METHOD Reset

VAR
	
END_VAR


// --- A Stuck Feedback Keeps the Fault ---

IF o_xContactor = i_xFeedback THEN
	
	o_xFeedbackMissing	:= FALSE;
	o_xFeedbackStuck	:= FALSE;
	
END_IF
