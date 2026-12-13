(*==============================================================================
	Name		: FB_CleaningCycle
	Brief		: Fixed Cleaning Order, Steps Filled In by Derived FBs
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fixed Cleaning Order, Steps Filled In by Derived FBs

(*
	Template: the Base Owns the Order PreRinse, Wash, FinalRinse and Start, Hold, Resume, Stop, Fault and Reset
	Abstract Steps PreRinse, Wash, FinalRinse, StopAll Must Be Filled In; the Hook StepTimeout May Be Overridden
	Safe State: Fault With StopAll(); Stop, Hold and the End of the Cycle Also Call StopAll()
	A Step Change Keeps the Outputs: the Next Step Sets Its Own, So A Running Pump Does Not Drop
	Derived Steps Restart Their Step Timer on l_xStateEntry, So Resume Runs the Held Step From Its Start
	Fault Is Left Only by A Reset Edge; A Timeout Is A Past Event, One Reset Clears It
*)

FUNCTION_BLOCK ABSTRACT FB_CleaningCycle

VAR_INPUT
	
	i_xStart		: BOOL;				// Start the Cycle (Rising Edge)
	i_xHold			: BOOL;				// Hold the Cycle (Rising Edge)
	i_xResume		: BOOL;				// Resume the Held Step (Rising Edge)
	i_xStop			: BOOL;				// Stop the Cycle (Rising Edge)
	i_xReset		: BOOL;				// Reset the Fault (Rising Edge)
	i_tStepTimeout	: TIME := T#30S;	// Max Time for One Step, Default of the Hook StepTimeout
	
END_VAR

VAR_OUTPUT
	
	o_eState		: EN_CleaningState;	// Active State
	o_eFault		: EN_CleaningFault;	// Fault Since the Last Reset
	o_eTimeoutState	: EN_CleaningState;	// Step That Timed Out (Idle = None)
	o_xBusy			: BOOL;				// A Step Is Running
	
END_VAR

VAR
	
	l_rtStart		: R_TRIG;			// Start Edge
	l_rtHold		: R_TRIG;			// Hold Edge
	l_rtResume		: R_TRIG;			// Resume Edge
	l_rtStop		: R_TRIG;			// Stop Edge
	l_rtReset		: R_TRIG;			// Reset Edge
	l_tonState		: TON;				// Time In the Active Step
	l_tStepTimeout	: TIME;				// Timeout of the Active Step From the Hook
	l_eLastState	: EN_CleaningState;	// State of the Previous Cycle
	l_xStateEntry	: BOOL;				// First Cycle of A State (Also Restarts the Step Timer of the Derived FB)
	l_eResumeState	: EN_CleaningState;	// Step to Resume After Held
	
END_VAR


// --- Command Edges and Step Timer ---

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

o_xBusy	:=	(o_eState = EN_CleaningState.PreRinse)	OR
			(o_eState = EN_CleaningState.Wash)		OR
			(o_eState = EN_CleaningState.FinalRinse);

// The Step Timer Restarts on Every State Change; the Hook Gives the Timeout of the Step
l_xStateEntry	:= o_eState <> l_eLastState;
l_eLastState	:= o_eState;

l_tStepTimeout := THIS^.StepTimeout(
	i_eState	:= o_eState);

l_tonState(
	IN	:= o_xBusy AND NOT l_xStateEntry,
	PT	:= l_tStepTimeout);



// --- Transitions Valid In Every State ---

// A Failed Step (For Example A Broken Heater) Must Not Keep the Outputs on Forever
IF o_xBusy AND l_tonState.Q THEN
	
	o_eFault		:= EN_CleaningFault.StepTimeout;
	o_eTimeoutState	:= o_eState;
	StopAll();
	o_eState	:= EN_CleaningState.Fault;
	
ELSIF l_rtStop.Q AND (o_xBusy OR (o_eState = EN_CleaningState.Held)) THEN
	
	StopAll();
	o_eState := EN_CleaningState.Stopped;
	
ELSIF l_rtHold.Q AND o_xBusy THEN
	
	l_eResumeState	:= o_eState;
	StopAll();
	o_eState	:= EN_CleaningState.Held;
	
END_IF



// --- The Template: The Order of the Steps Is Fixed Here for Every Cleaning Type ---

CASE o_eState OF
	
	EN_CleaningState.Idle,
	EN_CleaningState.Done,
	EN_CleaningState.Stopped:
		
		IF l_rtStart.Q THEN
			
			o_eState := EN_CleaningState.PreRinse;
			
		END_IF
		
	EN_CleaningState.PreRinse:
		
		// No StopAll() Between Steps: the Next Step Sets Its Own Outputs
		IF THIS^.PreRinse() THEN
			
			o_eState := EN_CleaningState.Wash;
			
		END_IF
		
	EN_CleaningState.Wash:
		
		IF THIS^.Wash() THEN
			
			o_eState := EN_CleaningState.FinalRinse;
			
		END_IF
		
	EN_CleaningState.FinalRinse:
		
		// End of the Cycle: All Outputs Off
		IF THIS^.FinalRinse() THEN
			
			StopAll();
			o_eState := EN_CleaningState.Done;
			
		END_IF
		
	EN_CleaningState.Held:
		
		IF l_rtResume.Q THEN
			
			o_eState := l_eResumeState;
			
		END_IF
		
	EN_CleaningState.Fault:
		
		IF l_rtReset.Q THEN
			
			o_eFault		:= EN_CleaningFault.None;
			o_eTimeoutState	:= EN_CleaningState.Idle;
			o_eState		:= EN_CleaningState.Idle;
			
		END_IF
	
ELSE
	
	// Unknown State: Stop All Outputs and Go to the Safe State
	StopAll();
	o_eFault	:= EN_CleaningFault.UnknownState;
	o_eState	:= EN_CleaningState.Fault;
	
END_CASE

o_xBusy	:=	(o_eState = EN_CleaningState.PreRinse)	OR
			(o_eState = EN_CleaningState.Wash)		OR
			(o_eState = EN_CleaningState.FinalRinse);
