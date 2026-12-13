(*==============================================================================
	Name		: Start
	Brief		: Close the Contactor, Refused While Faulted
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Close the Contactor, Refused While Faulted

METHOD Start

VAR
	
END_VAR


// --- Close the Contactor, Refused While Faulted ---

IF NOT o_xFeedbackMissing AND NOT o_xFeedbackStuck THEN
	
	o_xContactor := TRUE;
	
END_IF
