(*==============================================================================
	Name		: ST_AlarmDefinition
	Brief		: Static Data of One Alarm
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Static Data of One Alarm

TYPE ST_AlarmDefinition :
STRUCT
	
	sText		: STRING(60);		// Alarm Text
	eClass		: EN_AlarmClass;	// Priority Class
	xLatching	: BOOL;				// Stays Active Until Acknowledged
	
END_STRUCT
END_TYPE
