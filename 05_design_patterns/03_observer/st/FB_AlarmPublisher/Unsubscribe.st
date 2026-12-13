(*==============================================================================
	Name		: Unsubscribe
	Brief		: Remove An Observer From the List
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Remove An Observer From the List

(*
	Sends Nothing to the Leaving Observer: It Keeps Its Last State
*)

METHOD Unsubscribe

VAR_INPUT
	
	i_itfObserver	: I_AlarmObserver;	// Observer to Remove
	
END_VAR

VAR
	
	l_eSlot	: EN_ObserverSlot;	// Observer Slot Loop Variable
	
END_VAR


// --- Remove An Observer From the List ---

FOR l_eSlot := EN_ObserverSlot.Slot1 TO EN_ObserverSlot.Slot4 DO
	
	IF	(i_itfObserver <> UDINT#0)					AND
		(l_aitfObservers[l_eSlot] = i_itfObserver)	THEN
		
		l_aitfObservers[l_eSlot]	:= 0;
		o_uiSubscribers				:= o_uiSubscribers - UINT#1;
		
	END_IF
	
END_FOR
