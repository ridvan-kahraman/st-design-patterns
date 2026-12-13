(*==============================================================================
	Name		: ST_Command
	Brief		: One Queued Command
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// One Queued Command

TYPE ST_Command :
STRUCT
	
	eType		: EN_CommandType;	// What to Do
	rParameter	: REAL;				// Speed (%) Or Wait Time (s)
	
END_STRUCT
END_TYPE
