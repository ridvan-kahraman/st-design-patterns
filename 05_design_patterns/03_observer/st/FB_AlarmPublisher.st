(*==============================================================================
	Name		: FB_AlarmPublisher
	Brief		: Detects Alarm Changes and Notifies Every Subscriber
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Detects Alarm Changes and Notifies Every Subscriber

FUNCTION_BLOCK FB_AlarmPublisher

VAR_INPUT
	
	i_axAlarms	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.EmergencyStop] OF BOOL;	// Alarm Conditions
	
END_VAR

VAR_OUTPUT
	
	o_uiSubscribers	: UINT;	// Registered Observers
	
END_VAR

VAR
	
	l_aitfObservers	: ARRAY[EN_ObserverSlot.Slot1..EN_ObserverSlot.Slot4] OF I_AlarmObserver;	// Registered Observers
	l_axLast		: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.EmergencyStop] OF BOOL;			// Conditions Already Published
	l_eAlarm		: EN_AlarmIdx;																// Alarm Loop Variable
	l_eSlot			: EN_ObserverSlot;															// Observer Slot Loop Variable
	
END_VAR


// --- Detects Alarm Changes and Notifies Every Subscriber ---

FOR l_eAlarm := EN_AlarmIdx.LevelHigh TO EN_AlarmIdx.EmergencyStop DO
	
	IF i_axAlarms[l_eAlarm] <> l_axLast[l_eAlarm] THEN
		
		// The Publisher Only Knows the Interface, Not Who Listens
		FOR l_eSlot := EN_ObserverSlot.Slot1 TO EN_ObserverSlot.Slot4 DO
			
			IF l_aitfObservers[l_eSlot] <> UDINT#0 THEN
				
				l_aitfObservers[l_eSlot].OnAlarm(
					i_eAlarm	:= l_eAlarm,
					i_xActive	:= i_axAlarms[l_eAlarm]);
				
			END_IF
			
		END_FOR
		
		l_axLast[l_eAlarm] := i_axAlarms[l_eAlarm];
		
	END_IF
	
END_FOR
