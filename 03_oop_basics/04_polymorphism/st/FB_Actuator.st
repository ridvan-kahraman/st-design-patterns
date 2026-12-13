(*==============================================================================
	Name		: FB_Actuator
	Brief		: Abstract Actuator Base
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Abstract Actuator Base

FUNCTION_BLOCK ABSTRACT FB_Actuator

VAR_OUTPUT
	
	o_xActive		: BOOL;		// Actuator Is Active
	o_udiCommands	: UDINT;	// Number of Activate Commands
	
END_VAR


// --- Nothing Cyclic: The Behaviour Lives In the Methods ---
