(*==============================================================================
	Name		: OnAlarm
	Brief		: Add One Line to the Event Log
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Add One Line to the Event Log

METHOD OnAlarm

VAR_INPUT
	
	i_eAlarm	: EN_AlarmIdx;	// Alarm That Changed
	i_xActive	: BOOL;			// TRUE = Raised, FALSE = Cleared
	
END_VAR

VAR
	
	l_eLine		: EN_EventLine;	// Event Line Loop Variable
	l_sCarry	: STRING(30);	// Text Moved to the Next Line
	l_sTemp		: STRING(30);	// Text Taken From the Current Line
	
END_VAR


// --- New Event Text: Alarm Number, EN_AlarmIdx Is the Key ---

IF i_xActive THEN
	
	l_sCarry := CONCAT('Alarm ', CONCAT(UINT_TO_STRING(TO_UINT(i_eAlarm)), ' Raised'));
	
ELSE
	
	l_sCarry := CONCAT('Alarm ', CONCAT(UINT_TO_STRING(TO_UINT(i_eAlarm)), ' Cleared'));
	
END_IF



// --- Put the New Event on Line 1 and Move the Older Events Down ---

FOR l_eLine := EN_EventLine.Line1 TO EN_EventLine.Line5 DO
	
	l_sTemp				:= o_asEvents[l_eLine];
	o_asEvents[l_eLine]	:= l_sCarry;
	l_sCarry			:= l_sTemp;
	
END_FOR

o_udiTotal := o_udiTotal + UDINT#1;
