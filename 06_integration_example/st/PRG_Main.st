(*==============================================================================
	Name		: PRG_Main
	Brief		: Fill Station Coordinator: Operating Mode, Alarms and HMI Status
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.3.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fill Station Coordinator: Operating Mode, Alarms and HMI Status

(*
	No Device Logic Here: the Station Owns Its Devices, the HMI Talks Only Through GVL_Hmi
*)

PROGRAM PRG_Main

VAR
	
	// Station
	fbStation		: FB_FillStation;		// Fill Station T100
	stStationCfg	: ST_FillStationCfg;	// Station Timeouts, Levels and Device Setup
	
	// Operating Mode
	eMode	: EN_OperatingMode;	// Accepted Operating Mode
	
	// Alarms
	fbAlarms		: FB_AlarmManager;														// Station Alarms
	axConditions	: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.PumpSetupInvalid] OF BOOL;	// Alarm Conditions
	
END_VAR


// --- Operating Mode ---

// A Mode Change Is Accepted Only While No Batch Runs; A Refused Request Falls Back to the Accepted Mode
IF GVL_Hmi.g_stCmd.eMode <> eMode THEN
	
	IF	(fbStation.o_eState = EN_FillStationState.Idle)	OR
		(fbStation.o_eState = EN_FillStationState.Done)	THEN
		
		eMode := GVL_Hmi.g_stCmd.eMode;
		
	ELSE
		
		GVL_Hmi.g_stCmd.eMode := eMode;
		
	END_IF
	
END_IF



// --- Fill Station ---

// The Station Runs First, So the Alarms Below See Its Outputs of This Cycle; It Sees the Fault Summary of the Last Cycle
fbStation(
	i_xStart				:= GVL_Hmi.g_stCmd.xStart,
	i_xHold					:= GVL_Hmi.g_stCmd.xHold,
	i_xResume				:= GVL_Hmi.g_stCmd.xResume,
	i_xStop					:= GVL_Hmi.g_stCmd.xStop,
	i_xReset				:= GVL_Hmi.g_stCmd.xReset,
	i_xManual				:= eMode = EN_OperatingMode.Manual,
	i_xManualV101Open		:= GVL_Hmi.g_stCmd.xManualV101Open,
	i_xManualV102Open		:= GVL_Hmi.g_stCmd.xManualV102Open,
	i_xManualPumpRun		:= GVL_Hmi.g_stCmd.xManualPumpRun,
	i_xFaultActive			:= fbAlarms.o_xFaultActive,
	i_rBatchLevel			:= GVL_Hmi.g_stCmd.rBatchLevel,
	i_rPumpSpeed			:= GVL_Hmi.g_stCmd.rPumpSpeed,
	i_stCfg					:= stStationCfg,
	i_iLevelRaw				:= GVL_Io.g_iLevelRaw,
	i_xLevelBelowHighHigh	:= GVL_Io.g_xLevelBelowHighHigh,
	i_xPumpOverloadOk		:= GVL_Io.g_xPumpOverloadOk,
	i_xV101OpenSwitch		:= GVL_Io.g_xV101OpenSwitch,
	i_xV101ClosedSwitch		:= GVL_Io.g_xV101ClosedSwitch,
	i_xV102ClosedSwitch		:= GVL_Io.g_xV102ClosedSwitch,
	o_xV101Coil				=> GVL_Io.g_xV101Coil,
	o_xV102Coil				=> GVL_Io.g_xV102Coil,
	o_rP101Speed			=> GVL_Io.g_rP101Speed);



// --- Alarms, In the Order of the Alarm Table ---

axConditions[EN_AlarmIdx.LevelHigh]				:= fbStation.o_rLevel >= REAL#85.0;
axConditions[EN_AlarmIdx.FloatSwitchHighHigh]	:= NOT fbStation.o_xLevelBelowHighHigh;
axConditions[EN_AlarmIdx.PumpOverload]			:= fbStation.o_ePumpFault = EN_PumpFault.Overload;
axConditions[EN_AlarmIdx.LevelSignalBad]		:= fbStation.o_eLevelFault <> EN_AnalogFault.None;
axConditions[EN_AlarmIdx.V101Fault]				:= fbStation.o_eV101Fault <> EN_ValveFault.None;
axConditions[EN_AlarmIdx.EmergencyStop]			:= NOT GVL_Io.g_xEmergencyStopOk;
axConditions[EN_AlarmIdx.StepTimeout]			:= fbStation.o_xStepTimeout;
axConditions[EN_AlarmIdx.V102Fault]				:= fbStation.o_eV102Fault <> EN_ValveFault.None;
axConditions[EN_AlarmIdx.PumpSetupInvalid]		:= fbStation.o_ePumpFault = EN_PumpFault.InvalidSetup;

fbAlarms(
	i_axConditions	:= axConditions,
	i_xAcknowledge	:= GVL_Hmi.g_stCmd.xReset);



// --- HMI Status ---

GVL_Hmi.g_stStatus.eMode				:= eMode;
GVL_Hmi.g_stStatus.eState				:= fbStation.o_eState;
GVL_Hmi.g_stStatus.rLevel				:= fbStation.o_rLevel;
GVL_Hmi.g_stStatus.rP101Speed			:= fbStation.o_rP101Speed;
GVL_Hmi.g_stStatus.eV101Status			:= fbStation.o_eV101Status;
GVL_Hmi.g_stStatus.eV102Status			:= fbStation.o_eV102Status;
GVL_Hmi.g_stStatus.eV101Fault			:= fbStation.o_eV101Fault;
GVL_Hmi.g_stStatus.eV102Fault			:= fbStation.o_eV102Fault;
GVL_Hmi.g_stStatus.ePumpFault			:= fbStation.o_ePumpFault;
GVL_Hmi.g_stStatus.eLevelFault			:= fbStation.o_eLevelFault;
GVL_Hmi.g_stStatus.xLevelBelowHighHigh	:= fbStation.o_xLevelBelowHighHigh;
GVL_Hmi.g_stStatus.eTimeoutState		:= fbStation.o_eTimeoutState;
GVL_Hmi.g_stStatus.udiBatches			:= fbStation.o_udiBatches;
GVL_Hmi.g_stStatus.udiAborted			:= fbStation.o_udiAborted;
GVL_Hmi.g_stStatus.xReadyToStart		:= fbStation.o_xReadyToStart;
GVL_Hmi.g_stStatus.eTopAlarm			:= fbAlarms.o_eTopAlarm;
GVL_Hmi.g_stStatus.uiActiveAlarms		:= fbAlarms.o_uiActiveCount;
GVL_Hmi.g_stStatus.uiUnackedAlarms		:= fbAlarms.o_uiUnackedCount;
GVL_Hmi.g_stStatus.xHorn				:= fbAlarms.o_xHorn;
