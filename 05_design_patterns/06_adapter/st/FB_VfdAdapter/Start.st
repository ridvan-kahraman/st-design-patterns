(*==============================================================================
	Name		: Start
	Brief		: Set the Run Bit, Refused While Faulted
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Set the Run Bit, Refused While Faulted

METHOD Start

VAR
	
END_VAR


// --- Set the Run Bit, Refused While Faulted ---

IF NOT l_xFault THEN
	
	o_wControlWord.0 := TRUE;
	
END_IF
