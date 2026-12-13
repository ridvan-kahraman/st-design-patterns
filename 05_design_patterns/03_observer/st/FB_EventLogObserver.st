(*==============================================================================
	Name		: FB_EventLogObserver
	Brief		: Keeps the Last Five Alarm Events
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Keeps the Last Five Alarm Events

FUNCTION_BLOCK FB_EventLogObserver IMPLEMENTS I_AlarmObserver

VAR_OUTPUT
	
	o_asEvents	: ARRAY[EN_EventLine.Line1..EN_EventLine.Line5] OF STRING(30);	// Newest Event First
	o_udiTotal	: UDINT;						// Events Logged Since Start
	
END_VAR


// --- Updated Only Through OnAlarm ---
