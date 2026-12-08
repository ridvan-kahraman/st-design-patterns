(*******************************************************************************
* Name		: FB_HornObserver
* Project	: ST Design Patterns
* Brief		: Sounds the Horn While Alarms Are Active
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Sounds the Horn While Alarms Are Active

FUNCTION_BLOCK FB_HornObserver IMPLEMENTS I_AlarmObserver

VAR_OUTPUT
	
	o_xHorn		: BOOL;	// Horn Output
	o_uiActive	: UINT;	// Active Alarms Seen
	
END_VAR


// --- Updated Only Through OnAlarm ---
