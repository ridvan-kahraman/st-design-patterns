(*==============================================================================
	Name		: GVL_Alarms
	Brief		: Alarm Table of the Filling Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarm Table of the Filling Station

{attribute 'qualified_only'}
VAR_GLOBAL CONSTANT
	
	// Alarm Range
	c_eFirstAlarm	: EN_AlarmIdx := EN_AlarmIdx.LevelHigh;			// First Alarm
	c_eLastAlarm	: EN_AlarmIdx := EN_AlarmIdx.PumpSetupInvalid;	// Last Alarm
	
	// Alarm Table
	c_astAlarmTable	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF ST_AlarmDefinition := [
		(sText := 'Tank T100 Level High',				eClass := EN_AlarmClass.Warning,	xLatching := FALSE),
		(sText := 'Tank T100 Float Switch High High',	eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Feed Pump P101 Overload',			eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Level Transmitter LT101 Signal Bad',	eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Inlet Valve V101 Fault',				eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Emergency Stop Pressed',				eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Fill Station Step Timeout',			eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Drain Valve V102 Fault',				eClass := EN_AlarmClass.Fault,		xLatching := TRUE),
		(sText := 'Feed Pump P101 Setup Invalid',		eClass := EN_AlarmClass.Fault,		xLatching := TRUE)];	// Alarm Definitions
	
END_VAR
