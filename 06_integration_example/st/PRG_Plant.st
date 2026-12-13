(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of Valves, Pump and Tank
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.3.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of Valves, Pump and Tank

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
*)

PROGRAM PRG_Plant

VAR
	
	// Simulated Field Devices
	rLevel			: REAL;	// Simulated Level (%)
	tonV101Open		: TON;	// V101 Travel to Open
	tonV101Close	: TON;	// V101 Travel to Closed
	tonV102Close	: TON;	// V102 Travel to Closed
	
END_VAR


// --- Plant Simulation of Valves, Pump and Tank ---

IF GVL_Sim.g_xEnable THEN
	
	// Valves Reach Their End After the Travel Time; A Stuck Switch Never Reports It, A Switch Stuck Active Always Does
	tonV101Open(
		IN	:= GVL_Io.g_xV101Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	tonV101Close(
		IN	:= NOT GVL_Io.g_xV101Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	tonV102Close(
		IN	:= NOT GVL_Io.g_xV102Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	GVL_Io.g_xV101OpenSwitch	:=	(tonV101Open.Q AND NOT GVL_Sim.g_xInjectV101Stuck)	OR
									GVL_Sim.g_xInjectV101OpenSwitchOn;
	
	GVL_Io.g_xV101ClosedSwitch	:=	(tonV101Close.Q AND NOT GVL_Sim.g_xInjectV101CloseStuck)	OR
									GVL_Sim.g_xInjectV101ClosedSwitchOn;
	
	GVL_Io.g_xV102ClosedSwitch	:=	(tonV102Close.Q AND NOT GVL_Sim.g_xInjectV102Stuck)	OR
									GVL_Sim.g_xInjectV102ClosedSwitchOn;
	
	// Inflow Needs An Open Inlet and A Running Pump; Outflow Through the Open Drain
	IF tonV101Open.Q AND NOT GVL_Sim.g_xInjectNoInflow THEN
		
		rLevel := rLevel + GVL_Io.g_rP101Speed * REAL#0.005;
		
	END_IF
	
	IF NOT tonV102Close.Q AND NOT GVL_Sim.g_xInjectDrainBlocked THEN
		
		rLevel := rLevel - REAL#0.6;
		
	END_IF
	
	rLevel := LIMIT(REAL#0.0, rLevel, REAL#100.0);
	
	// A Wire Break Drives the Raw Value Below the Range; A Level High Test Shows 90 %
	IF GVL_Sim.g_xInjectLevelWireBreak THEN
		
		GVL_Io.g_iLevelRaw := -INT#1000;
		
	ELSIF GVL_Sim.g_xInjectLevelHigh THEN
		
		// Transmitter Reads 90 % Without Changing the Simulated Level
		GVL_Io.g_iLevelRaw := REAL_TO_INT(REAL#90.0 * REAL#276.48);
		
	ELSE
		
		GVL_Io.g_iLevelRaw := REAL_TO_INT(rLevel * REAL#276.48);
		
	END_IF
	
	// Safety Signals Read TRUE While Healthy
	GVL_Io.g_xLevelBelowHighHigh	:= (rLevel < REAL#97.0) AND NOT GVL_Sim.g_xInjectHighHigh;
	GVL_Io.g_xPumpOverloadOk		:= NOT GVL_Sim.g_xInjectOverload;
	GVL_Io.g_xEmergencyStopOk		:= NOT GVL_Sim.g_xInjectEmergencyStop;
	
END_IF
