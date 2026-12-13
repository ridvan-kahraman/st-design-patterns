(*==============================================================================
	Name		: FB_HornObserver
	Brief		: Sounds the Horn While Alarms Are Active
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Sounds the Horn While Alarms Are Active

FUNCTION_BLOCK FB_HornObserver IMPLEMENTS I_AlarmObserver

VAR_OUTPUT
	
	o_xHorn		: BOOL;	// Horn Output
	o_uiActive	: UINT;	// Active Alarms Seen
	
END_VAR


// --- Updated Only Through OnAlarm ---
