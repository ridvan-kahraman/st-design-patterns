(*==============================================================================
	Name		: ST_AlarmStatus
	Brief		: Runtime Data of One Alarm
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Runtime Data of One Alarm

TYPE ST_AlarmStatus :
STRUCT
	
	xActive			: BOOL;		// Alarm Active
	xUnacknowledged	: BOOL;		// Waiting for Acknowledge
	udiOccurrences	: UDINT;	// Number of Times Raised
	
END_STRUCT
END_TYPE
