(*==============================================================================
	Name		: FB_Motor
	Brief		: Base Motor With Start Stop and Feedback Check
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Base Motor With Start Stop and Feedback Check

(*
	Safe State on Fault: Contactor Off; A New Start Edge Is Needed After the Reset
	Reset: Rising Edge Only, Clears the Fault Only While Feedback Agrees With the Output
*)

FUNCTION_BLOCK FB_Motor

VAR_INPUT
	
	i_xStart		: BOOL;			// Start Command (Edge)
	i_xStop			: BOOL;			// Stop Command, Has Priority
	i_xFeedback		: BOOL;			// Contactor Feedback
	i_xResetFault	: BOOL;			// Reset Fault (Rising Edge)
	i_tFeedbackTime	: TIME := T#2S;	// Max Time Until Feedback
	
END_VAR

VAR_OUTPUT
	
	o_xRun		: BOOL;				// Contactor Output
	o_xFault	: BOOL;				// Feedback Fault Active (Summary of o_eFault)
	o_eFault	: EN_MotorFault;	// Active Fault
	o_udiStarts	: UDINT;			// Number of Starts
	
END_VAR

VAR
	
	l_rtStart		: R_TRIG;	// Start Edge
	l_tonFeedback	: TON;		// Feedback Supervision
	l_rtRun			: R_TRIG;	// Run Output Edge, Counts the Starts
	l_rtReset		: R_TRIG;	// Reset Edge
	
END_VAR


// --- Start Counter ---

// A Start Counts When the Final Output of the Previous Call Rose, After Derived FBs Ran
l_rtRun(
	CLK	:= o_xRun);

IF l_rtRun.Q THEN
	
	o_udiStarts := o_udiStarts + UDINT#1;
	
END_IF



// --- Start and Stop ---

l_rtStart(
	CLK	:= i_xStart);

// Start on Edge, Stop and Fault Have Priority
IF l_rtStart.Q AND (o_eFault = EN_MotorFault.None) THEN
	
	o_xRun := TRUE;
	
END_IF

IF i_xStop OR (o_eFault <> EN_MotorFault.None) THEN
	
	o_xRun := FALSE;
	
END_IF



// --- Feedback Supervision and Fault ---

// Feedback Must Follow the Output Within the Supervision Time
l_tonFeedback(
	IN	:= o_xRun <> i_xFeedback,
	PT	:= i_tFeedbackTime);

IF l_tonFeedback.Q AND (o_eFault = EN_MotorFault.None) THEN
	
	IF o_xRun THEN
		
		o_eFault := EN_MotorFault.FeedbackMissing;
		
	ELSE
		
		o_eFault := EN_MotorFault.FeedbackStuck;
		
	END_IF
	
	o_xRun := FALSE;
	
END_IF

// Reset on the Rising Edge, Only While Feedback Agrees With the Output
l_rtReset(
	CLK	:= i_xResetFault);

IF l_rtReset.Q AND (o_xRun = i_xFeedback) THEN
	
	o_eFault := EN_MotorFault.None;
	
END_IF

o_xFault := o_eFault <> EN_MotorFault.None;
