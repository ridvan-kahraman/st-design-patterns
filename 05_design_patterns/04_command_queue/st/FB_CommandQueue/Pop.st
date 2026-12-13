(*==============================================================================
	Name		: Pop
	Brief		: Take the Oldest Command, FALSE If Empty
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.3
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Take the Oldest Command, FALSE If Empty

METHOD Pop : BOOL

VAR_OUTPUT
	
	o_stCommand	: ST_Command;	// Oldest Command
	
END_VAR

VAR
	
	l_eSlot		: EN_QueueSlot;	// Slot Loop Variable
	l_ePrev		: EN_QueueSlot;	// Slot One Below the Current Slot
	l_stEmpty	: ST_Command;	// Empty Entry (eType None)
	
END_VAR


// --- Take the Oldest Command, FALSE If Empty ---

IF l_uiCount = UINT#0 THEN
	
	o_stCommand.eType	:= EN_CommandType.None;
	Pop					:= FALSE;
	
ELSE
	
	o_stCommand := l_astBuffer[EN_QueueSlot.Slot0];
	
	// Every Other Entry Moves One Slot Down, the Last Slot Becomes Empty
	FOR l_eSlot := EN_QueueSlot.Slot0 TO EN_QueueSlot.Slot7 DO
		
		IF l_eSlot <> EN_QueueSlot.Slot0 THEN
			
			l_astBuffer[l_ePrev] := l_astBuffer[l_eSlot];
			
		END_IF
		
		l_ePrev := l_eSlot;
		
	END_FOR
	
	l_astBuffer[EN_QueueSlot.Slot7]	:= l_stEmpty;
	l_uiCount						:= l_uiCount - UINT#1;
	Pop								:= TRUE;
	
END_IF
