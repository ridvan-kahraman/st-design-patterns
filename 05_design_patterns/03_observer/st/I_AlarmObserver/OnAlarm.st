(*==============================================================================
	Name		: OnAlarm
	Brief		: Called by the Publisher on Every Alarm Change
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Called by the Publisher on Every Alarm Change

METHOD OnAlarm

VAR_INPUT
	
	i_eAlarm	: EN_AlarmIdx;	// Alarm That Changed
	i_xActive	: BOOL;			// TRUE = Raised, FALSE = Cleared
	
END_VAR
