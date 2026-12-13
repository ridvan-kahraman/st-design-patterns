(*==============================================================================
	Name		: FB_CommandQueue
	Brief		: First In First Out Shift Queue of Commands
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// First In First Out Shift Queue of Commands

(*
	Oldest Entry Always In Slot0; Pop Moves Every Other Entry One Slot Down
	Push Refuses A Command That Cannot Run: Queue Full (Lost), Type None, Parameter Out of Range (Rejected)
*)

FUNCTION_BLOCK FB_CommandQueue

VAR CONSTANT
	
	c_uiSize	: UINT := TO_UINT(EN_QueueSlot.Slot7) + UINT#1;	// Queue Capacity
	c_rSpeedMax	: REAL := 100.0;								// Highest Pump Speed (%)
	c_rWaitMax	: REAL := 60.0;									// Longest Wait (s)
	
END_VAR

VAR
	
	l_astBuffer		: ARRAY[EN_QueueSlot.Slot0..EN_QueueSlot.Slot7] OF ST_Command;	// Queue Entries, Oldest In Slot0 (Empty Entry: eType None)
	l_uiCount		: UINT;															// Entries In the Queue
	l_udiLost		: UDINT;														// Commands Rejected Because the Queue Was Full
	l_udiRejected	: UDINT;														// Commands Rejected Because the Parameter Was Out of Range
	
END_VAR


// --- The Queue Has No Cyclic Work, Only Methods ---
