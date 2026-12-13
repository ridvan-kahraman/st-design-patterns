(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Valves
	fbV101		: FB_ValveActuator;	// Inlet Valve V101
	fbV102		: FB_ValveActuator;	// Drain Valve V102
	fbD103		: FB_ValveActuator;	// Vent Damper D103
	
	// Valve Setup
	stV101Setup	: ST_ValveSetup :=
		(xHasOpenSwitch := TRUE, xHasClosedSwitch := TRUE, xHasCloseCoil := FALSE, tStroke := T#1S);	// V101: Two Switches, Spring Return
	stV102Setup	: ST_ValveSetup :=
		(xHasOpenSwitch := FALSE, xHasClosedSwitch := TRUE, xHasCloseCoil := FALSE, tStroke := T#1S);	// V102: Closed Switch Only
	stD103Setup	: ST_ValveSetup :=
		(xHasOpenSwitch := FALSE, xHasClosedSwitch := FALSE, xHasCloseCoil := TRUE, tStroke := T#1S);	// D103: No Switches, Two Coils
	
	// Operator Commands
	xFill		: BOOL;				// Open the Inlet Valve
	xDrain		: BOOL;				// Open the Drain Valve
	xVent		: BOOL;				// Open the Vent Damper
	xReset		: BOOL;				// Reset All Faults
	
END_VAR


// --- Main Program ---

fbV101(
	i_xOpen			:= xFill,
	i_xOpenSwitch	:= GVL_Io.g_xV101OpenSwitch,
	i_xClosedSwitch	:= GVL_Io.g_xV101ClosedSwitch,
	i_xReset		:= xReset,
	i_stSetup		:= stV101Setup,
	o_xOpenCoil		=> GVL_Io.g_xV101Coil);

fbV102(
	i_xOpen			:= xDrain,
	i_xClosedSwitch	:= GVL_Io.g_xV102ClosedSwitch,
	i_xReset		:= xReset,
	i_stSetup		:= stV102Setup,
	o_xOpenCoil		=> GVL_Io.g_xV102Coil);

fbD103(
	i_xOpen			:= xVent,
	i_xReset		:= xReset,
	i_stSetup		:= stD103Setup,
	o_xOpenCoil		=> GVL_Io.g_xD103OpenCoil,
	o_xCloseCoil	=> GVL_Io.g_xD103CloseCoil);
