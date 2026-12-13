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
	
	// Publisher and Observers
	fbPublisher	: FB_AlarmPublisher;	// Alarm Source
	fbHorn		: FB_HornObserver;		// Horn
	fbEventLog	: FB_EventLogObserver;	// Event Log
	
	// Panel Lamps: Late Joiners Through the Same Interface
	fbLamp1			: FB_HornObserver;	// Alarm Lamp on Operator Panel 1
	fbLamp2			: FB_HornObserver;	// Alarm Lamp on Operator Panel 2
	fbLamp3			: FB_HornObserver;	// Alarm Lamp on Operator Panel 3
	xLampsJoin		: BOOL;				// Subscribe the Three Lamps (Rising Edge)
	xLampsLeave		: BOOL;				// Unsubscribe the Three Lamps (Rising Edge)
	rtLampsJoin		: R_TRIG;			// Edge of Lamps Join
	rtLampsLeave	: R_TRIG;			// Edge of Lamps Leave
	xLamp1Joined	: BOOL;				// Subscribe Result of Lamp 1
	xLamp2Joined	: BOOL;				// Subscribe Result of Lamp 2
	xLamp3Joined	: BOOL;				// Subscribe Result of Lamp 3
	
	// Alarm Conditions and Registration
	axAlarms		: ARRAY[EN_AlarmIdx.LevelHigh..EN_AlarmIdx.EmergencyStop] OF BOOL;	// Alarm Conditions
	xInitDone		: BOOL;																// Observers Registered
	xLogEnabled		: BOOL := TRUE;														// Event Log Subscribed
	xLogSubscribed	: BOOL;																// Event Log Registration State
	
END_VAR


// --- Register Once at Start ---

IF NOT xInitDone THEN
	
	fbPublisher.Subscribe(
		i_itfObserver	:= fbHorn);
	
	xInitDone := TRUE;
	
END_IF

// Observers Can Join Or Leave at Runtime
IF xLogEnabled AND NOT xLogSubscribed THEN
	
	xLogSubscribed := fbPublisher.Subscribe(
		i_itfObserver	:= fbEventLog);
	
ELSIF NOT xLogEnabled AND xLogSubscribed THEN
	
	fbPublisher.Unsubscribe(
		i_itfObserver	:= fbEventLog);
	
	xLogSubscribed := FALSE;
	
END_IF

rtLampsJoin(
	CLK	:= xLampsJoin);

rtLampsLeave(
	CLK	:= xLampsLeave);

IF rtLampsJoin.Q THEN
	
	xLamp1Joined := fbPublisher.Subscribe(
		i_itfObserver	:= fbLamp1);
	
	xLamp2Joined := fbPublisher.Subscribe(
		i_itfObserver	:= fbLamp2);
	
	xLamp3Joined := fbPublisher.Subscribe(
		i_itfObserver	:= fbLamp3);
	
END_IF

IF rtLampsLeave.Q THEN
	
	fbPublisher.Unsubscribe(
		i_itfObserver	:= fbLamp1);
	
	fbPublisher.Unsubscribe(
		i_itfObserver	:= fbLamp2);
	
	fbPublisher.Unsubscribe(
		i_itfObserver	:= fbLamp3);
	
END_IF

fbPublisher(
	i_axAlarms	:= axAlarms);
