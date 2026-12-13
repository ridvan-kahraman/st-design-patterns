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
	
	// Actuators
	fbV101			: FB_Valve;		// Inlet Valve V101
	fbP101			: FB_Pump;		// Feed Pump P101
	fbE101			: FB_Heater;	// Tank Heater E101
	xWaterPresent	: BOOL;			// Heater Covered With Water
	
	// Actuator List
	apActuators	: ARRAY[EN_ActuatorIdx.InletValve..EN_ActuatorIdx.TankHeater] OF POINTER TO FB_Actuator;	// Every Actuator Seen As the Base Type
	eActuator	: EN_ActuatorIdx;																			// Actuator Loop Variable
	uiAccepted	: UINT;																						// Actuators That Accepted Activate
	
	// Operator Commands
	xAllOn			: BOOL;		// Activate All
	xAllOff			: BOOL;		// Deactivate All
	xToggleValve	: BOOL;		// Toggle V101
	rtAllOn			: R_TRIG;	// Edge of Activate All
	rtAllOff		: R_TRIG;	// Edge of Deactivate All
	rtToggleValve	: R_TRIG;	// Edge of Toggle V101
	
END_VAR


// --- Cyclic Calls First: the Methods Below See This Cycle's Inputs ---

fbV101();
fbP101();

fbE101(
	i_xWaterPresent	:= xWaterPresent);



// --- One List, Three Different FB Types ---

apActuators[EN_ActuatorIdx.InletValve]	:= ADR(fbV101);
apActuators[EN_ActuatorIdx.FeedPump]	:= ADR(fbP101);
apActuators[EN_ActuatorIdx.TankHeater]	:= ADR(fbE101);

rtAllOn(
	CLK	:= xAllOn);

rtAllOff(
	CLK	:= xAllOff);

rtToggleValve(
	CLK	:= xToggleValve);

// Same Call for Every Element, Each FB Runs Its Own Activate; the List Is Filled Above Every Cycle
IF rtAllOn.Q THEN
	
	uiAccepted := 0;
	
	FOR eActuator := EN_ActuatorIdx.InletValve TO EN_ActuatorIdx.TankHeater DO
		
		IF apActuators[eActuator]^.Activate() THEN
			
			uiAccepted := uiAccepted + UINT#1;
			
		END_IF
		
	END_FOR
	
END_IF

IF rtAllOff.Q THEN
	
	FOR eActuator := EN_ActuatorIdx.InletValve TO EN_ActuatorIdx.TankHeater DO
		
		apActuators[eActuator]^.Deactivate();
		
	END_FOR
	
END_IF

IF rtToggleValve.Q THEN
	
	fbV101.Toggle();
	
END_IF
