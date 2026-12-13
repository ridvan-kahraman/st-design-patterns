(*==============================================================================
	Name		: Toggle
	Brief		: Switch the State, Same Code for Every Actuator
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Switch the State, Same Code for Every Actuator

METHOD Toggle

VAR
	
END_VAR


// --- Late Binding: THIS^ Calls the Activate Or Deactivate of the Real FB ---

IF o_xActive THEN
	
	THIS^.Deactivate();
	
ELSE
	
	THIS^.Activate();
	
END_IF
