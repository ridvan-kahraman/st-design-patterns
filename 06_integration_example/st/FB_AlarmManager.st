(*==============================================================================
	Name		: FB_AlarmManager
	Brief		: Alarm Table With Latch, Acknowledge and Priority List
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.4
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarm Table With Latch, Acknowledge and Priority List

FUNCTION_BLOCK FB_AlarmManager

VAR_INPUT
	
	i_axConditions	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF BOOL;	// Alarm Conditions From the Process
	i_xAcknowledge	: BOOL;																	// Acknowledge All (Rising Edge)
	
END_VAR

VAR_OUTPUT
	
	o_astStatus			: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF ST_AlarmStatus;	// Status Per Alarm
	o_aeActiveList		: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF EN_AlarmIdx;	// Active Alarms, Highest Class First (None = Empty Slot)
	o_eTopAlarm			: EN_AlarmIdx;																	// Highest Priority Active Alarm (None = No Alarm)
	o_uiActiveCount		: UINT;																			// Active Alarms
	o_uiUnackedCount	: UINT;																			// Unacknowledged Alarms
	o_xFaultActive		: BOOL;																			// At Least One Fault Active
	o_xHorn				: BOOL;																			// Horn: New Warning Or Fault Not Yet Acknowledged
	
END_VAR

VAR
	
	l_axLastConditions	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF BOOL;	// Conditions of the Previous Cycle
	l_rtAcknowledge		: R_TRIG;																// Acknowledge Edge
	l_eAlarm			: EN_AlarmIdx;															// Alarm Loop Variable
	l_eSlot				: EN_AlarmIdx;															// Active List Slot Loop Variable
	l_eClass			: EN_AlarmClass;														// Class Loop Variable
	l_xPlaced			: BOOL;																	// Alarm Already Put Into the List
	
END_VAR


// --- Update Every Alarm From Its Condition ---

l_rtAcknowledge(
	CLK	:= i_xAcknowledge);

FOR l_eAlarm := GVL_Alarms.c_eFirstAlarm TO GVL_Alarms.c_eLastAlarm DO
	
	// Acknowledge First, So An Alarm Raised In the Same Cycle Stays Unacknowledged
	IF l_rtAcknowledge.Q THEN
		
		o_astStatus[l_eAlarm].xUnacknowledged := FALSE;
		
	END_IF
	
	// New Occurrence on the Rising Edge of the Condition
	IF i_axConditions[l_eAlarm] AND NOT l_axLastConditions[l_eAlarm] THEN
		
		o_astStatus[l_eAlarm].xActive			:= TRUE;
		o_astStatus[l_eAlarm].xUnacknowledged	:= TRUE;
		o_astStatus[l_eAlarm].udiOccurrences	:= o_astStatus[l_eAlarm].udiOccurrences + UDINT#1;
		
	END_IF
	
	// A Latching Alarm Clears Only Once Acknowledged and the Condition Is Gone
	IF NOT i_axConditions[l_eAlarm] THEN
		
		IF	NOT GVL_Alarms.c_astAlarmTable[l_eAlarm].xLatching	OR
			NOT o_astStatus[l_eAlarm].xUnacknowledged			THEN
			
			o_astStatus[l_eAlarm].xActive := FALSE;
			
		END_IF
		
	END_IF
	
	l_axLastConditions[l_eAlarm] := i_axConditions[l_eAlarm];
	
END_FOR



// --- Build the Active List: Faults First, Then Warnings, Then Info ---

o_uiActiveCount		:= 0;
o_uiUnackedCount	:= 0;
o_xFaultActive		:= FALSE;
o_xHorn				:= FALSE;

// Empty the List Before It Is Built Again
FOR l_eSlot := GVL_Alarms.c_eFirstAlarm TO GVL_Alarms.c_eLastAlarm DO
	
	o_aeActiveList[l_eSlot] := EN_AlarmIdx.None;
	
END_FOR

FOR l_eClass := EN_AlarmClass.Fault TO EN_AlarmClass.Info BY -SINT#1 DO
	
	FOR l_eAlarm := GVL_Alarms.c_eFirstAlarm TO GVL_Alarms.c_eLastAlarm DO
		
		IF	o_astStatus[l_eAlarm].xActive								AND
			(GVL_Alarms.c_astAlarmTable[l_eAlarm].eClass = l_eClass)	THEN
			
			o_uiActiveCount	:= o_uiActiveCount + UINT#1;
			l_xPlaced		:= FALSE;
			
			// Put the Alarm Into the First Empty Slot
			FOR l_eSlot := GVL_Alarms.c_eFirstAlarm TO GVL_Alarms.c_eLastAlarm DO
				
				IF	NOT l_xPlaced									AND
					(o_aeActiveList[l_eSlot] = EN_AlarmIdx.None)	THEN
					
					o_aeActiveList[l_eSlot]	:= l_eAlarm;
					l_xPlaced				:= TRUE;
					
				END_IF
				
			END_FOR
			
		END_IF
		
	END_FOR
	
END_FOR

// The First Slot Holds the Highest Priority Alarm (None When the List Is Empty)
o_eTopAlarm := o_aeActiveList[GVL_Alarms.c_eFirstAlarm];



// --- Summary Outputs ---

FOR l_eAlarm := GVL_Alarms.c_eFirstAlarm TO GVL_Alarms.c_eLastAlarm DO
	
	IF o_astStatus[l_eAlarm].xUnacknowledged THEN
		
		o_uiUnackedCount := o_uiUnackedCount + UINT#1;
		
		IF GVL_Alarms.c_astAlarmTable[l_eAlarm].eClass <> EN_AlarmClass.Info THEN
			
			o_xHorn := TRUE;
			
		END_IF
		
	END_IF
	
	IF	o_astStatus[l_eAlarm].xActive										AND
		(GVL_Alarms.c_astAlarmTable[l_eAlarm].eClass = EN_AlarmClass.Fault)	THEN
		
		o_xFaultActive := TRUE;
		
	END_IF
	
END_FOR
