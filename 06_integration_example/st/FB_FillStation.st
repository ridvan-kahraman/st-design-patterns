(*==============================================================================
	Name		: FB_FillStation
	Brief		: Fill Station: State Machine With Hold, Stop and Fault, Owns Its Devices
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fill Station: State Machine With Hold, Stop and Fault, Owns Its Devices

(*
	Safe State: Fault, V101 and V102 Coils Off, P101 Hard Stop
	Every Running Step and Holding / Stopping Has Its Own Timeout From i_stCfg; A Timeout Leads to Fault
	Fault Is Left Only by A Reset While No Fault Alarm Is Active and the Pump Ramp Is at 0
	Interlocks: P101 Runs Only While V101 Is Open and LSHH101 Is Not Tripped; V101 Stays Open Until P101 Is at 0
	Manual Mode: Devices Follow the Manual Commands, Only In Idle and Done
	Start Is Accepted Only While V102 Is Confirmed Closed (o_xReadyToStart); A Start Edge Refused Is Not Stored
*)

FUNCTION_BLOCK FB_FillStation

VAR_INPUT
	
	i_xStart				: BOOL;					// Start A Batch (Rising Edge)
	i_xHold					: BOOL;					// Hold the Batch (Rising Edge)
	i_xResume				: BOOL;					// Resume the Held Batch (Rising Edge)
	i_xStop					: BOOL;					// Stop and Abort the Batch (Rising Edge)
	i_xReset				: BOOL;					// Reset Faults (Rising Edge)
	i_xManual				: BOOL;					// Manual Mode Active
	i_xManualV101Open		: BOOL;					// Manual: Open V101
	i_xManualV102Open		: BOOL;					// Manual: Open V102
	i_xManualPumpRun		: BOOL;					// Manual: Run P101
	i_xFaultActive			: BOOL;					// A Fault Alarm Is Active (From FB_AlarmManager)
	i_rBatchLevel			: REAL := 70.0;			// Level to Fill to (%)
	i_rPumpSpeed			: REAL := 80.0;			// Pump Speed Setpoint (%)
	i_stCfg					: ST_FillStationCfg;	// Timeouts, Levels and Device Setup
	i_iLevelRaw				: INT;					// LT101 Raw Value
	i_xLevelBelowHighHigh	: BOOL;					// LSHH101: TRUE = Below High High
	i_xPumpOverloadOk		: BOOL;					// P101 Overload Relay Not Tripped
	i_xV101OpenSwitch		: BOOL;					// V101 Open End Switch
	i_xV101ClosedSwitch		: BOOL;					// V101 Closed End Switch
	i_xV102ClosedSwitch		: BOOL;					// V102 Closed End Switch
	
END_VAR

VAR_OUTPUT
	
	o_eState				: EN_FillStationState;	// Active State
	o_xV101Coil				: BOOL;					// V101 Coil
	o_xV102Coil				: BOOL;					// V102 Coil
	o_rP101Speed			: REAL;					// P101 Speed Reference (%)
	o_rLevel				: REAL;					// Tank Level (%)
	o_eLevelFault			: EN_AnalogFault;		// LT101 Fault
	o_xLevelBelowHighHigh	: BOOL;					// LSHH101 Not Tripped (Filtered)
	o_eV101Status			: EN_ValveStatus;		// V101 Status
	o_eV101Fault			: EN_ValveFault;		// V101 Fault
	o_eV102Status			: EN_ValveStatus;		// V102 Status
	o_eV102Fault			: EN_ValveFault;		// V102 Fault
	o_ePumpFault			: EN_PumpFault;			// P101 Fault
	o_xStepTimeout			: BOOL;					// A Step Timed Out, Cleared by Reset
	o_eTimeoutState			: EN_FillStationState;	// State That Timed Out (Idle = None)
	o_udiBatches			: UDINT;				// Finished Batches
	o_udiAborted			: UDINT;				// Batches Stopped by the Operator
	o_xReadyToStart			: BOOL;					// Start Accepted Now: Idle Or Done, Auto, No Fault, V102 Closed
	
END_VAR

VAR
	
	l_fbLevel		: FB_AnalogInput;		// LT101 Level Transmitter
	l_fbHighHigh	: FB_Debounce;			// LSHH101 Trip Filter
	l_fbV101		: FB_ValveActuator;		// Inlet Valve V101
	l_fbV102		: FB_ValveActuator;		// Drain Valve V102
	l_fbP101		: FB_PumpDrive;			// Feed Pump P101
	l_rtStart		: R_TRIG;				// Start Edge
	l_rtHold		: R_TRIG;				// Hold Edge
	l_rtResume		: R_TRIG;				// Resume Edge
	l_rtStop		: R_TRIG;				// Stop Edge
	l_rtReset		: R_TRIG;				// Reset Edge
	l_tonState		: TON;					// Time In the Active State
	l_tStateTimeout	: TIME;					// Timeout of the Active State (T#0S = None)
	l_eLastState	: EN_FillStationState;	// State of the Previous Cycle
	l_xStateEntry	: BOOL;					// First Cycle of A State
	l_eResumeState	: EN_FillStationState;	// State to Resume After Held
	l_xResetReq		: BOOL;					// Reset Request In Fault, Valid for c_tResetWindow
	l_tonResetWin	: TON;					// Reset Request Window
	l_xBatchActive	: BOOL;					// A Running Step Is Active (OpenInlet to Draining)
	l_xStopAllowed	: BOOL;					// Stop Accepted: Running Step, Holding Or Held
	l_xInletOpen	: BOOL;					// V101 Confirmed Open
	l_xInletClosed	: BOOL;					// V101 Confirmed Closed
	l_xDrainClosed	: BOOL;					// V102 Confirmed Closed
	l_xPumpStopped	: BOOL;					// P101 Ramp at Zero
	l_xPumpPermit	: BOOL;					// Interlock: V101 Open and LSHH101 Not Tripped
	l_xV101Cmd		: BOOL;					// Command to V101 From the State
	l_xV102Cmd		: BOOL;					// Command to V102 From the State
	l_xPumpCmd		: BOOL;					// Command to P101 From the State
	l_xHardStop		: BOOL;					// P101 Hard Stop From the State
	
END_VAR

VAR CONSTANT
	
	c_tResetWindow		: TIME := T#500MS;	// Reset Request Window After the Reset Edge
	c_rBatchLevelMin	: REAL := 5.0;		// Lowest Allowed Batch Level (%)
	c_rBatchLevelMax	: REAL := 80.0;		// Highest Allowed Batch Level (%), Below Level High
	
END_VAR


// --- Signals and Device Feedback ---

l_fbLevel(
	i_iRaw	:= i_iLevelRaw);

o_rLevel		:= l_fbLevel.o_rValue;
o_eLevelFault	:= l_fbLevel.o_eFault;

// The Filter Works on the Trip Signal, So A Healthy Switch Reads Healthy From the First Cycle
l_fbHighHigh(
	i_xRaw		:= NOT i_xLevelBelowHighHigh,
	i_tOnDelay	:= T#100MS,
	i_tOffDelay	:= T#1S);

o_xLevelBelowHighHigh := NOT l_fbHighHigh.o_xOut;

// Feedback of the Previous Device Call
l_xInletOpen	:= l_fbV101.o_eStatus = EN_ValveStatus.Open;
l_xInletClosed	:= l_fbV101.o_eStatus = EN_ValveStatus.Closed;
l_xDrainClosed	:= l_fbV102.o_eStatus = EN_ValveStatus.Closed;
l_xPumpStopped	:= l_fbP101.o_xStopped;
l_xPumpPermit	:= l_xInletOpen AND o_xLevelBelowHighHigh;

// A New Batch Never Fills While the Tank Still Drains: Start Needs V102 Confirmed Closed
o_xReadyToStart	:=	l_xDrainClosed		AND
					NOT i_xManual		AND
					NOT i_xFaultActive	AND
					((o_eState = EN_FillStationState.Idle) OR (o_eState = EN_FillStationState.Done));

l_rtStart(
	CLK	:= i_xStart);

l_rtHold(
	CLK	:= i_xHold);

l_rtResume(
	CLK	:= i_xResume);

l_rtStop(
	CLK	:= i_xStop);

l_rtReset(
	CLK	:= i_xReset);



// --- Reset Request Window ---

// A Reset Edge In Fault Stays Valid for c_tResetWindow, So Alarms Acknowledged by the Same Press Can Clear First
IF l_rtReset.Q AND (o_eState = EN_FillStationState.Fault) THEN
	
	l_xResetReq := TRUE;
	
END_IF

l_tonResetWin(
	IN	:= l_xResetReq,
	PT	:= c_tResetWindow);

IF l_tonResetWin.Q THEN
	
	l_xResetReq := FALSE;
	
END_IF



// --- State Timer and Timeout ---

// The State Timer Restarts on Every State Change
l_xStateEntry	:= o_eState <> l_eLastState;
l_eLastState	:= o_eState;

CASE o_eState OF
	
	EN_FillStationState.OpenInlet:
		
		l_tStateTimeout := i_stCfg.tOpenInletTimeout;
		
	EN_FillStationState.Filling:
		
		l_tStateTimeout := i_stCfg.tFillingTimeout;
		
	EN_FillStationState.CloseInlet:
		
		l_tStateTimeout := i_stCfg.tCloseInletTimeout;
		
	EN_FillStationState.Draining:
		
		l_tStateTimeout := i_stCfg.tDrainingTimeout;
		
	EN_FillStationState.Holding:
		
		l_tStateTimeout := i_stCfg.tHoldingTimeout;
		
	EN_FillStationState.Stopping:
		
		l_tStateTimeout := i_stCfg.tStoppingTimeout;
	
ELSE
	
	// Waiting States Have No Timeout
	l_tStateTimeout := T#0S;
	
END_CASE

l_tonState(
	IN	:= (l_tStateTimeout > T#0S) AND NOT l_xStateEntry,
	PT	:= l_tStateTimeout);

l_xBatchActive	:=	(o_eState = EN_FillStationState.OpenInlet)	OR
					(o_eState = EN_FillStationState.Filling)	OR
					(o_eState = EN_FillStationState.CloseInlet)	OR
					(o_eState = EN_FillStationState.Draining);

l_xStopAllowed	:=	l_xBatchActive								OR
					(o_eState = EN_FillStationState.Holding)	OR
					(o_eState = EN_FillStationState.Held);



// --- Transitions Valid In Every State ---

// A Fault Alarm Or A Timeout Wins Over Every Other Transition
IF	(o_eState <> EN_FillStationState.Fault)	AND
	(i_xFaultActive OR l_tonState.Q)		THEN
	
	IF l_tonState.Q THEN
		
		o_xStepTimeout	:= TRUE;
		o_eTimeoutState	:= o_eState;
		
	END_IF
	
	o_eState := EN_FillStationState.Fault;
	
ELSIF l_rtStop.Q AND l_xStopAllowed THEN
	
	o_eState := EN_FillStationState.Stopping;
	
ELSIF l_rtHold.Q AND l_xBatchActive THEN
	
	// Resume Rule: the Inlet Must Be Open Again Before the Pump Runs
	IF o_eState = EN_FillStationState.Filling THEN
		
		l_eResumeState := EN_FillStationState.OpenInlet;
		
	ELSE
		
		l_eResumeState := o_eState;
		
	END_IF
	
	o_eState := EN_FillStationState.Holding;
	
END_IF



// --- State Machine ---

CASE o_eState OF
	
	EN_FillStationState.Idle:
		
		IF l_rtStart.Q AND o_xReadyToStart THEN
			
			o_eState := EN_FillStationState.OpenInlet;
			
		END_IF
		
	EN_FillStationState.Done:
		
		IF i_xManual THEN
			
			o_eState := EN_FillStationState.Idle;
			
		ELSIF l_rtStart.Q AND o_xReadyToStart THEN
			
			o_eState := EN_FillStationState.OpenInlet;
			
		END_IF
		
	EN_FillStationState.OpenInlet:
		
		IF l_xInletOpen THEN
			
			o_eState := EN_FillStationState.Filling;
			
		END_IF
		
	EN_FillStationState.Filling:
		
		IF o_rLevel >= LIMIT(c_rBatchLevelMin, i_rBatchLevel, c_rBatchLevelMax) THEN
			
			o_eState := EN_FillStationState.CloseInlet;
			
		END_IF
		
	EN_FillStationState.CloseInlet:
		
		IF l_xPumpStopped AND l_xInletClosed THEN
			
			o_eState := EN_FillStationState.Draining;
			
		END_IF
		
	EN_FillStationState.Draining:
		
		IF o_rLevel < i_stCfg.rEmptyLevel THEN
			
			o_udiBatches	:= o_udiBatches + UDINT#1;
			o_eState		:= EN_FillStationState.Done;
			
		END_IF
		
	EN_FillStationState.Holding:
		
		IF	l_xPumpStopped	AND
			l_xInletClosed	AND
			l_xDrainClosed	THEN
			
			o_eState := EN_FillStationState.Held;
			
		END_IF
		
	EN_FillStationState.Held:
		
		IF l_rtResume.Q THEN
			
			o_eState := l_eResumeState;
			
		END_IF
		
	EN_FillStationState.Stopping:
		
		IF	l_xPumpStopped	AND
			l_xInletClosed	AND
			l_xDrainClosed	THEN
			
			o_udiAborted	:= o_udiAborted + UDINT#1;
			o_eState		:= EN_FillStationState.Idle;
			
		END_IF
		
	EN_FillStationState.Fault:
		
		// A Reset Request Clears the Timeout; the State Is Left With No Fault Alarm Left and the Pump Ramp at 0
		IF l_xResetReq THEN
			
			o_xStepTimeout	:= FALSE;
			o_eTimeoutState	:= EN_FillStationState.Idle;
			
			IF NOT i_xFaultActive AND l_xPumpStopped THEN
				
				l_xResetReq	:= FALSE;
				o_eState	:= EN_FillStationState.Idle;
				
			END_IF
			
		END_IF
	
ELSE
	
	// Unknown State: Go to the Safe State
	o_eState := EN_FillStationState.Fault;
	
END_CASE



// --- Commands From the State ---

// Everything Off Unless the State Below Sets It
l_xV101Cmd	:= FALSE;
l_xV102Cmd	:= FALSE;
l_xPumpCmd	:= FALSE;
l_xHardStop	:= FALSE;

CASE o_eState OF
	
	EN_FillStationState.Idle,
	EN_FillStationState.Done:
		
		// Manual Mode: Each Device Follows Its Manual Command; the Pump Also Needs the Manual V101 Command
		IF i_xManual THEN
			
			l_xV101Cmd	:= i_xManualV101Open;
			l_xV102Cmd	:= i_xManualV102Open;
			l_xPumpCmd	:= i_xManualPumpRun AND i_xManualV101Open;
			
		END_IF
		
	EN_FillStationState.OpenInlet:
		
		l_xV101Cmd := TRUE;
		
	EN_FillStationState.Filling:
		
		l_xV101Cmd	:= TRUE;
		l_xPumpCmd	:= TRUE;
		
	EN_FillStationState.Draining:
		
		l_xV102Cmd := TRUE;
		
	EN_FillStationState.CloseInlet,
	EN_FillStationState.Holding,
	EN_FillStationState.Held,
	EN_FillStationState.Stopping:
		
		// Pump Ramps Down; V101 Follows the Interlock Below
		l_xPumpCmd := FALSE;
		
	EN_FillStationState.Fault:
		
		// Safe State: Coils Off, Pump Stopped at Once
		l_xHardStop := TRUE;
	
ELSE
	
	l_xHardStop := TRUE;
	
END_CASE

// Interlock: V101 Stays Open Until P101 Is at 0, So the Pump Never Runs Against A Closed Inlet (Not on A Hard Stop)
l_xV101Cmd := l_xV101Cmd OR (NOT l_xPumpStopped AND NOT l_xHardStop);



// --- Devices ---

l_fbV101(
	i_xOpen			:= l_xV101Cmd,
	i_xOpenSwitch	:= i_xV101OpenSwitch,
	i_xClosedSwitch	:= i_xV101ClosedSwitch,
	i_xReset		:= i_xReset,
	i_stSetup		:= i_stCfg.stV101,
	o_xOpenCoil		=> o_xV101Coil,
	o_eStatus		=> o_eV101Status,
	o_eFault		=> o_eV101Fault);

l_fbV102(
	i_xOpen			:= l_xV102Cmd,
	i_xClosedSwitch	:= i_xV102ClosedSwitch,
	i_xReset		:= i_xReset,
	i_stSetup		:= i_stCfg.stV102,
	o_xOpenCoil		=> o_xV102Coil,
	o_eStatus		=> o_eV102Status,
	o_eFault		=> o_eV102Fault);

// Interlock: P101 Runs Only While V101 Is Open and LSHH101 Is Not Tripped
l_fbP101(
	i_xRun			:= l_xPumpCmd AND l_xPumpPermit,
	i_rSpeed		:= i_rPumpSpeed,
	i_xOverloadOk	:= i_xPumpOverloadOk,
	i_xHardStop		:= l_xHardStop,
	i_xReset		:= i_xReset,
	i_stSetup		:= i_stCfg.stPump,
	o_rSpeed		=> o_rP101Speed,
	o_eFault		=> o_ePumpFault);
