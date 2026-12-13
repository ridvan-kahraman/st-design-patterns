(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Alarm Manager
	fbAlarms		: FB_AlarmManager;	// Station Alarm Manager
	xAcknowledge	: BOOL;				// Operator Acknowledge
	
	// Alarm Data
	axConditions	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.EmergencyStop] OF BOOL;	// Alarm Conditions
	xLevelHigh		: BOOL;																// Level High Condition With Hysteresis
	sTopAlarm		: STRING(60);														// Text of the Highest Priority Active Alarm
	
END_VAR

VAR CONSTANT
	
	// Alarm Limits
	c_rLevelHighOn		: REAL := 85.0;	// Level High Raised at Or Above (%)
	c_rLevelHighOff		: REAL := 83.0;	// Level High Cleared Below (%)
	c_rLevelHighHigh	: REAL := 95.0;	// Level High High Raised at Or Above (%)
	c_rAirPressureMin	: REAL := 4.0;	// Air Pressure Low Below (bar)
	
END_VAR


// --- Alarm Conditions, In the Order of the Alarm Table ---

// Level High With A 2 % Band, So A Level Resting at the Limit Does Not Chatter
IF GVL_Io.g_rLevel >= c_rLevelHighOn THEN
	
	xLevelHigh := TRUE;
	
ELSIF GVL_Io.g_rLevel < c_rLevelHighOff THEN
	
	xLevelHigh := FALSE;
	
END_IF

axConditions[EN_AlarmIdx.LevelHigh]			:= xLevelHigh;
axConditions[EN_AlarmIdx.LevelHighHigh]		:= GVL_Io.g_rLevel >= c_rLevelHighHigh;
axConditions[EN_AlarmIdx.PumpOverload]		:= NOT GVL_Io.g_xPumpOverloadOk;
axConditions[EN_AlarmIdx.FilterDirty]		:= NOT GVL_Io.g_xFilterClean;
axConditions[EN_AlarmIdx.AirPressureLow]	:= GVL_Io.g_rAirPressure < c_rAirPressureMin;
axConditions[EN_AlarmIdx.EmergencyStop]		:= NOT GVL_Io.g_xEmergencyStopOk;



// --- Alarm Manager and Outputs ---

fbAlarms(
	i_axConditions	:= axConditions,
	i_xAcknowledge	:= xAcknowledge,
	o_xHorn			=> GVL_Io.g_xHorn);

IF fbAlarms.o_eTopAlarm <> EN_AlarmIdx.None THEN
	
	sTopAlarm := GVL_Alarms.c_astAlarmTable[fbAlarms.o_eTopAlarm].sText;
	
ELSE
	
	sTopAlarm := '';
	
END_IF
