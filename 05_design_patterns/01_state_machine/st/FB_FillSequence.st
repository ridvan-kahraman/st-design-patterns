(*==============================================================================
	Name		: FB_FillSequence
	Brief		: Batch Fill Sequence: State Machine With Hold, Stop and Fault
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Batch Fill Sequence: State Machine With Hold, Stop and Fault

(*
	Safe State: Fault, Inlet and Drain Closed; Every Waiting State Also Keeps Both Valves Closed
	PreDrain, Filling and Draining Have Their Own Timeout From i_stCfg; A Timeout Leads to Fault
	Fault Is Left Only by A Reset Edge While the Level Signal Is Good and the Configuration Is Valid
	The First Fault Stays In o_eFault Until That Reset
*)

FUNCTION_BLOCK FB_FillSequence

VAR_INPUT
	
	i_xStart			: BOOL;					// Start A Batch (Rising Edge)
	i_xHold				: BOOL;					// Hold the Batch (Rising Edge)
	i_xResume			: BOOL;					// Resume the Held Batch (Rising Edge)
	i_xStop				: BOOL;					// Stop the Batch (Rising Edge)
	i_xReset			: BOOL;					// Reset the Fault (Rising Edge)
	i_rLevel			: REAL;					// Tank Level (%)
	i_xLevelSignalOk	: BOOL;					// Level Signal In Range
	i_stCfg				: ST_FillSequenceCfg;	// Levels, Settle Time and Step Timeouts
	
END_VAR

VAR_OUTPUT
	
	o_eState		: EN_FillSequenceState;	// Active State
	o_eFault		: EN_FillSequenceFault;	// First Fault Since the Last Reset
	o_xInletValve	: BOOL;					// Inlet Valve Open
	o_xDrainValve	: BOOL;					// Drain Valve Open
	o_udiBatches	: UDINT;				// Finished Batches
	o_udiAborted	: UDINT;				// Batches Stopped by the Operator
	
END_VAR

VAR
	
	l_rtStart		: R_TRIG;				// Start Edge
	l_rtHold		: R_TRIG;				// Hold Edge
	l_rtResume		: R_TRIG;				// Resume Edge
	l_rtStop		: R_TRIG;				// Stop Edge
	l_rtReset		: R_TRIG;				// Reset Edge
	l_tonState		: TON;					// Time In the Active State
	l_tonSettle		: TON;					// Settling Time
	l_tStateTimeout	: TIME;					// Timeout of the Active State (T#0S = None)
	l_eTimeoutFault	: EN_FillSequenceFault;	// Fault Code If the Active State Times Out
	l_eNewFault		: EN_FillSequenceFault;	// Fault Found This Cycle
	l_eLastState	: EN_FillSequenceState;	// State of the Previous Cycle
	l_xStateEntry	: BOOL;					// First Cycle of A State
	l_eResumeState	: EN_FillSequenceState;	// State to Resume After Held
	l_xCfgValid		: BOOL;					// Configuration Inside the Allowed Limits
	l_xRunning		: BOOL;					// A Holdable Step Is Active (PreDrain to Draining)
	l_xStopAllowed	: BOOL;					// Stop Accepted: CheckReady, A Running Step Or Held
	
END_VAR

VAR CONSTANT
	
	c_rEmptyLevelMax	: REAL := 10.0;	// Highest Allowed Empty Level (%)
	c_rBatchLevelMax	: REAL := 95.0;	// Highest Allowed Batch Level (%)
	
END_VAR


// --- Command Edges and Configuration Check ---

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

l_xCfgValid	:=	(i_stCfg.rEmptyLevel >= REAL#0.0)			AND
				(i_stCfg.rEmptyLevel <= c_rEmptyLevelMax)	AND
				(i_stCfg.rBatchLevel > i_stCfg.rEmptyLevel)	AND
				(i_stCfg.rBatchLevel <= c_rBatchLevelMax)	AND
				(i_stCfg.tSettleTime > T#0S)				AND
				(i_stCfg.tPreDrainTimeout > T#0S)			AND
				(i_stCfg.tFillTimeout > T#0S)				AND
				(i_stCfg.tDrainTimeout > T#0S);



// --- State Entry and Timers ---

// Entry Action: Every State Change Restarts the State Timer and the Settle Timer
l_xStateEntry	:= o_eState <> l_eLastState;
l_eLastState	:= o_eState;

CASE o_eState OF
	
	EN_FillSequenceState.PreDrain:
		
		l_tStateTimeout	:= i_stCfg.tPreDrainTimeout;
		l_eTimeoutFault	:= EN_FillSequenceFault.PreDrainTimeout;
		
	EN_FillSequenceState.Filling:
		
		l_tStateTimeout	:= i_stCfg.tFillTimeout;
		l_eTimeoutFault	:= EN_FillSequenceFault.FillTimeout;
		
	EN_FillSequenceState.Draining:
		
		l_tStateTimeout	:= i_stCfg.tDrainTimeout;
		l_eTimeoutFault	:= EN_FillSequenceFault.DrainTimeout;
	
ELSE
	
	// Waiting States, CheckReady and Settling Have No Timeout
	l_tStateTimeout	:= T#0S;
	l_eTimeoutFault	:= EN_FillSequenceFault.None;
	
END_CASE

l_tonState(
	IN	:= (l_tStateTimeout > T#0S) AND NOT l_xStateEntry,
	PT	:= l_tStateTimeout);

l_tonSettle(
	IN	:= (o_eState = EN_FillSequenceState.Settling) AND NOT l_xStateEntry,
	PT	:= i_stCfg.tSettleTime);

l_xRunning	:=	(o_eState = EN_FillSequenceState.PreDrain)	OR
				(o_eState = EN_FillSequenceState.Filling)	OR
				(o_eState = EN_FillSequenceState.Settling)	OR
				(o_eState = EN_FillSequenceState.Draining);

l_xStopAllowed	:=	l_xRunning										OR
					(o_eState = EN_FillSequenceState.CheckReady)	OR
					(o_eState = EN_FillSequenceState.Held);



// --- Transitions Valid In Every State ---

// Fault Causes In Priority Order: Signal, Configuration, Timeout
IF NOT i_xLevelSignalOk THEN
	
	l_eNewFault := EN_FillSequenceFault.LevelSignalBad;
	
ELSIF NOT l_xCfgValid THEN
	
	l_eNewFault := EN_FillSequenceFault.InvalidCfg;
	
ELSIF l_tonState.Q THEN
	
	l_eNewFault := l_eTimeoutFault;
	
ELSE
	
	l_eNewFault := EN_FillSequenceFault.None;
	
END_IF

// A Fault Wins Over Every Command
IF		(o_eState <> EN_FillSequenceState.Fault)	AND
		(l_eNewFault <> EN_FillSequenceFault.None)	THEN
	
	o_eFault	:= l_eNewFault;
	o_eState	:= EN_FillSequenceState.Fault;
	
ELSIF l_rtStop.Q AND l_xStopAllowed THEN
	
	o_udiAborted	:= o_udiAborted + UDINT#1;
	o_eState		:= EN_FillSequenceState.Stopped;
	
ELSIF l_rtHold.Q AND l_xRunning THEN
	
	l_eResumeState	:= o_eState;
	o_eState		:= EN_FillSequenceState.Held;
	
END_IF



// --- State Machine ---

CASE o_eState OF
	
	EN_FillSequenceState.Idle,
	EN_FillSequenceState.Done,
	EN_FillSequenceState.Stopped:
		
		IF l_rtStart.Q THEN
			
			o_eState := EN_FillSequenceState.CheckReady;
			
		END_IF
		
	EN_FillSequenceState.CheckReady:
		
		// Leftover From A Previous Batch Is Drained First
		IF i_rLevel < i_stCfg.rEmptyLevel THEN
			
			o_eState := EN_FillSequenceState.Filling;
			
		ELSE
			
			o_eState := EN_FillSequenceState.PreDrain;
			
		END_IF
		
	EN_FillSequenceState.PreDrain:
		
		IF i_rLevel < i_stCfg.rEmptyLevel THEN
			
			o_eState := EN_FillSequenceState.Filling;
			
		END_IF
		
	EN_FillSequenceState.Filling:
		
		IF i_rLevel >= i_stCfg.rBatchLevel THEN
			
			o_eState := EN_FillSequenceState.Settling;
			
		END_IF
		
	EN_FillSequenceState.Settling:
		
		IF l_tonSettle.Q THEN
			
			o_eState := EN_FillSequenceState.Draining;
			
		END_IF
		
	EN_FillSequenceState.Draining:
		
		IF i_rLevel < i_stCfg.rEmptyLevel THEN
			
			o_udiBatches	:= o_udiBatches + UDINT#1;
			o_eState		:= EN_FillSequenceState.Done;
			
		END_IF
		
	EN_FillSequenceState.Held:
		
		// Back to the Held Step; Its Timers Start Again
		IF l_rtResume.Q THEN
			
			o_eState := l_eResumeState;
			
		END_IF
		
	EN_FillSequenceState.Fault:
		
		// A Timeout Is A Past Event: One Reset Clears It Once the Signal and the Configuration Are Good
		IF		l_rtReset.Q			AND
				i_xLevelSignalOk	AND
				l_xCfgValid			THEN
			
			o_eFault	:= EN_FillSequenceFault.None;
			o_eState	:= EN_FillSequenceState.Idle;
			
		END_IF
	
ELSE
	
	// Unknown State: Go to the Safe State
	o_eFault	:= EN_FillSequenceFault.UnknownState;
	o_eState	:= EN_FillSequenceState.Fault;
	
END_CASE



// --- Outputs Depend Only on the State ---

o_xInletValve	:= o_eState = EN_FillSequenceState.Filling;
o_xDrainValve	:=	(o_eState = EN_FillSequenceState.PreDrain)	OR
					(o_eState = EN_FillSequenceState.Draining);
