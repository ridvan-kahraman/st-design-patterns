(*==============================================================================
	Name		: Subscribe
	Brief		: Register An Observer, FALSE If the List Is Full
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Register An Observer, FALSE If the List Is Full

(*
	A New Observer Hears Every Alarm Already Active Once, So A Late Joiner Starts With the Right State
*)

METHOD Subscribe : BOOL

VAR_INPUT
	
	i_itfObserver	: I_AlarmObserver;	// Observer to Register
	
END_VAR

VAR
	
	l_eSlot		: EN_ObserverSlot;	// Observer Slot Loop Variable
	l_eAlarm	: EN_AlarmIdx;		// Alarm Loop Variable
	l_xKnown	: BOOL;				// Observer Was Registered Before
	
END_VAR


// --- Register An Observer, FALSE If the List Is Full ---

Subscribe	:= FALSE;
l_xKnown	:= FALSE;

IF i_itfObserver <> UDINT#0 THEN
	
	// Registering Twice Is Ignored
	FOR l_eSlot := EN_ObserverSlot.Slot1 TO EN_ObserverSlot.Slot4 DO
		
		IF l_aitfObservers[l_eSlot] = i_itfObserver THEN
			
			l_xKnown	:= TRUE;
			Subscribe	:= TRUE;
			
		END_IF
		
	END_FOR
	
	// Take the First Free Slot
	FOR l_eSlot := EN_ObserverSlot.Slot1 TO EN_ObserverSlot.Slot4 DO
		
		IF NOT Subscribe AND (l_aitfObservers[l_eSlot] = UDINT#0) THEN
			
			l_aitfObservers[l_eSlot]	:= i_itfObserver;
			o_uiSubscribers				:= o_uiSubscribers + UINT#1;
			Subscribe					:= TRUE;
			
		END_IF
		
	END_FOR
	
END_IF



// --- A New Observer Gets the Alarms Already Published As Active ---

IF Subscribe AND NOT l_xKnown THEN
	
	FOR l_eAlarm := EN_AlarmIdx.LevelHigh TO EN_AlarmIdx.EmergencyStop DO
		
		IF l_axLast[l_eAlarm] THEN
			
			i_itfObserver.OnAlarm(
				i_eAlarm	:= l_eAlarm,
				i_xActive	:= TRUE);
			
		END_IF
		
	END_FOR
	
END_IF
