(*==============================================================================
	Name		: FB_ValveActuator
	Brief		: On Off Valve With Position Estimate and Optional End Switches
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// On Off Valve With Position Estimate and Optional End Switches

(*
	Safe State on Fault: Both Coils Off, A Spring Return Valve Closes, A Bistable Valve Stays
	Unknown Start Position: the First Stroke Is A Full Stroke Towards the Command
	Reset: Rising Edge Only, Clears the Fault Only When Its Cause Is Gone
	An UnexpectedMove Fault Clears Only While the Valve Is Confirmed at An End
*)

FUNCTION_BLOCK FB_ValveActuator

VAR_INPUT
	
	i_xOpen			: BOOL;				// Command: TRUE = Open, FALSE = Closed
	i_xOpenSwitch	: BOOL;				// Open End Switch
	i_xClosedSwitch	: BOOL;				// Closed End Switch
	i_xReset		: BOOL;				// Fault Reset (Rising Edge)
	i_stSetup		: ST_ValveSetup;	// Valve Hardware
	
END_VAR

VAR_OUTPUT
	
	o_xOpenCoil		: BOOL;										// Open Coil
	o_xCloseCoil	: BOOL;										// Close Coil, Bistable Valves Only
	o_rPosition		: REAL;										// Estimated Position (0 - 100 %)
	o_eStatus		: EN_ValveStatus := EN_ValveStatus.Stopped;	// Valve Status
	o_eFault		: EN_ValveFault;							// Active Fault
	
END_VAR

VAR
	
	l_tNow				: TIME;			// Time of This Call
	l_tLast				: TIME;			// Time of the Previous Call
	l_rStep				: REAL;			// Position Change This Call (%)
	l_iDirection		: INT;			// Drive Direction: 1 Open, -1 Close, 0 None
	l_iLastDirection	: INT;			// Drive Direction of the Previous Call
	l_iMotion			: INT;			// Physical Motion for the Estimate: 1 Open, -1 Close, 0 None
	l_xFirstCall		: BOOL := TRUE;	// No Previous Call Time Yet
	l_xSetupValid		: BOOL;			// Stroke Time and Timeout Factor Valid
	l_xAtOpen			: BOOL;			// Open End Confirmed
	l_xAtClosed			: BOOL;			// Closed End Confirmed
	l_xAtEnd			: BOOL;			// Valve Confirmed at the Open Or Closed End
	l_xMoving			: BOOL;			// Stroke Running Towards An Unconfirmed End
	l_xSwitchConflict	: BOOL;			// Open and Closed Switch Active Together
	l_tonMove			: TON;			// Stroke Supervision
	l_rtReset			: R_TRIG;		// Reset Edge
	l_xLastOpen			: BOOL;			// Command of the Previous Call
	
END_VAR


// --- Setup Check and Direction From the Command ---

l_xSetupValid := (i_stSetup.tStroke > T#0S) AND (i_stSetup.rTimeoutFactor >= REAL#1.0);

// Nothing Is Driven While Faulted
IF o_eFault <> EN_ValveFault.None THEN
	
	l_iDirection := INT#0;
	
ELSIF i_xOpen THEN
	
	l_iDirection := INT#1;
	
ELSE
	
	l_iDirection := -INT#1;
	
END_IF

// A Spring Return Valve Closes Whenever Its Coil Is Off
IF NOT i_stSetup.xHasCloseCoil AND (l_iDirection = INT#0) THEN
	
	l_iMotion := -INT#1;
	
ELSE
	
	l_iMotion := l_iDirection;
	
END_IF



// --- Integrate the Position Over Real Time ---

l_tNow := TIME();

IF l_xFirstCall THEN
	
	// Unknown Start Position: Assume the Far End So the First Stroke Is A Full Stroke
	IF i_xOpen THEN
		
		o_rPosition := REAL#0.0;
		
	ELSE
		
		o_rPosition := REAL#100.0;
		
	END_IF
	
	l_rStep			:= REAL#0.0;
	l_xFirstCall	:= FALSE;
	
ELSIF l_xSetupValid THEN
	
	l_rStep := REAL#100.0 * TIME_TO_REAL(l_tNow - l_tLast) / TIME_TO_REAL(i_stSetup.tStroke);
	
ELSE
	
	l_rStep := REAL#0.0;
	
END_IF

l_tLast		:= l_tNow;
o_rPosition	:= LIMIT(REAL#0.0, o_rPosition + INT_TO_REAL(l_iMotion) * l_rStep, REAL#100.0);



// --- Correct the Estimate With the Installed Switches ---

IF i_stSetup.xHasOpenSwitch THEN
	
	l_xAtOpen := i_xOpenSwitch;
	
	IF l_xAtOpen THEN
		
		o_rPosition := REAL#100.0;
		
	ELSIF o_rPosition > REAL#99.0 THEN
		
		// Hold Just Below Open Until the Switch Confirms
		o_rPosition := REAL#99.0;
		
	END_IF
	
ELSE
	
	l_xAtOpen := o_rPosition >= REAL#100.0;
	
END_IF

IF i_stSetup.xHasClosedSwitch THEN
	
	l_xAtClosed := i_xClosedSwitch;
	
	IF l_xAtClosed THEN
		
		o_rPosition := REAL#0.0;
		
	ELSIF o_rPosition < REAL#1.0 THEN
		
		// Hold Just Above Closed Until the Switch Confirms
		o_rPosition := REAL#1.0;
		
	END_IF
	
ELSE
	
	l_xAtClosed := o_rPosition <= REAL#0.0;
	
END_IF



// --- Stroke Supervision and Faults ---

IF l_iDirection = INT#1 THEN
	
	l_xMoving := NOT l_xAtOpen;
	
ELSIF l_iDirection = -INT#1 THEN
	
	l_xMoving := NOT l_xAtClosed;
	
ELSE
	
	l_xMoving := FALSE;
	
END_IF

// A Direction Change Restarts the Supervision Time
l_tonMove(
	IN	:= l_xMoving AND (l_iDirection = l_iLastDirection),
	PT	:= REAL_TO_TIME(TIME_TO_REAL(i_stSetup.tStroke) * i_stSetup.rTimeoutFactor));

l_iLastDirection := l_iDirection;

l_xSwitchConflict	:=	i_stSetup.xHasOpenSwitch	AND
						i_stSetup.xHasClosedSwitch	AND
						i_xOpenSwitch				AND
						i_xClosedSwitch;

// Fault Code, Most Fundamental Fault First
IF NOT l_xSetupValid THEN
	
	o_eFault := EN_ValveFault.InvalidSetup;
	
ELSIF l_xSwitchConflict THEN
	
	o_eFault := EN_ValveFault.SwitchConflict;
	
ELSIF l_tonMove.Q THEN
	
	o_eFault := EN_ValveFault.TravelTimeout;
	
ELSIF	(i_xOpen = l_xLastOpen)				AND
		(o_eStatus = EN_ValveStatus.Open)	AND
		i_stSetup.xHasOpenSwitch			AND
		NOT i_xOpenSwitch					THEN
	
	o_eFault := EN_ValveFault.UnexpectedMove;
	
ELSIF	(i_xOpen = l_xLastOpen)				AND
		(o_eStatus = EN_ValveStatus.Closed)	AND
		i_stSetup.xHasClosedSwitch			AND
		NOT i_xClosedSwitch					THEN
	
	o_eFault := EN_ValveFault.UnexpectedMove;
	
END_IF

// Reset on the Rising Edge, Only When the Cause Is Gone; A Lost Switch Must Be Back First
l_xAtEnd := l_xAtOpen OR l_xAtClosed;

l_rtReset(
	CLK	:= i_xReset);

IF	l_rtReset.Q													AND
	l_xSetupValid												AND
	NOT l_xSwitchConflict										AND
	((o_eFault <> EN_ValveFault.UnexpectedMove) OR l_xAtEnd)	THEN
	
	o_eFault := EN_ValveFault.None;
	
END_IF

l_xLastOpen := i_xOpen;



// --- Status and Coils ---

IF o_eFault <> EN_ValveFault.None THEN
	
	o_eStatus := EN_ValveStatus.Faulted;
	
ELSIF l_xAtOpen AND i_xOpen THEN
	
	o_eStatus := EN_ValveStatus.Open;
	
ELSIF l_xAtClosed AND NOT i_xOpen THEN
	
	o_eStatus := EN_ValveStatus.Closed;
	
ELSIF l_iDirection = INT#1 THEN
	
	o_eStatus := EN_ValveStatus.Opening;
	
ELSIF l_iDirection = -INT#1 THEN
	
	o_eStatus := EN_ValveStatus.Closing;
	
ELSE
	
	o_eStatus := EN_ValveStatus.Stopped;
	
END_IF

IF i_stSetup.xHasCloseCoil THEN
	
	// Bistable: Each Coil Only While Its Stroke Is Running
	o_xOpenCoil		:= o_eStatus = EN_ValveStatus.Opening;
	o_xCloseCoil	:= o_eStatus = EN_ValveStatus.Closing;
	
ELSE
	
	// Spring Return: the Coil Holds the Valve Open
	o_xOpenCoil		:= l_iDirection = INT#1;
	o_xCloseCoil	:= FALSE;
	
END_IF
