(*==============================================================================
	Name		: Clear
	Brief		: Remove All Commands
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Remove All Commands

METHOD Clear

VAR
	
	l_eSlot		: EN_QueueSlot;	// Slot Loop Variable
	l_stEmpty	: ST_Command;	// Empty Entry (eType None)
	
END_VAR


// --- Remove All Commands ---

FOR l_eSlot := EN_QueueSlot.Slot0 TO EN_QueueSlot.Slot7 DO
	
	l_astBuffer[l_eSlot] := l_stEmpty;
	
END_FOR

l_uiCount := 0;
