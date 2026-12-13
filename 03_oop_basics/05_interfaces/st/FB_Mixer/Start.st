(*==============================================================================
	Name		: Start
	Brief		: Start the Device
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Start the Device

METHOD Start : BOOL

VAR
	
END_VAR


// --- Refuse to Start With the Door Open ---

l_xRunning	:= i_xDoorClosed;
Start		:= l_xRunning;
