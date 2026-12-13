(*==============================================================================
	Name		: OnAlarm
	Brief		: Count Active Alarms and Drive the Horn
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Count Active Alarms and Drive the Horn

METHOD OnAlarm

VAR_INPUT
	
	i_eAlarm	: EN_AlarmIdx;	// Alarm That Changed
	i_xActive	: BOOL;			// TRUE = Raised, FALSE = Cleared
	
END_VAR


// --- Count Active Alarms and Drive the Horn ---

IF i_xActive THEN
	
	o_uiActive := o_uiActive + UINT#1;
	
ELSIF o_uiActive > UINT#0 THEN
	
	o_uiActive := o_uiActive - UINT#1;
	
END_IF

o_xHorn := o_uiActive > UINT#0;
