(*==============================================================================
	Name		: Reset
	Brief		: Send the Fault Reset Bit for One Call
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Send the Fault Reset Bit for One Call

METHOD Reset

VAR
	
END_VAR


// --- Bit 7 Goes Out With the Next Call of the Adapter ---

o_wControlWord.7 := TRUE;
