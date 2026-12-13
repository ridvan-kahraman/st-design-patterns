(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the End Switches
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the End Switches

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
*)

PROGRAM PRG_Plant

VAR
	
	// Simulated Field Devices
	tonV101Open		: TON;	// V101 Travel to Open
	tonV101Close	: TON;	// V101 Travel to Closed
	tonV102Close	: TON;	// V102 Travel to Closed
	
END_VAR


// --- Plant Simulation of the End Switches ---

IF GVL_Sim.g_xEnable THEN
	
	// Spring Return Valves Reach Their End After the Travel Time
	tonV101Open(
		IN	:= GVL_Io.g_xV101Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	tonV101Close(
		IN	:= NOT GVL_Io.g_xV101Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	tonV102Close(
		IN	:= NOT GVL_Io.g_xV102Coil,
		PT	:= GVL_Sim.g_tValveTravel);
	
	// A Stuck Switch Never Reports Its End, A Switch Stuck Active Always Does
	GVL_Io.g_xV101OpenSwitch	:=	(tonV101Open.Q AND NOT GVL_Sim.g_xInjectV101Stuck)	OR
									GVL_Sim.g_xInjectV101OpenSwitchOn;
	
	GVL_Io.g_xV101ClosedSwitch	:=	(tonV101Close.Q AND NOT GVL_Sim.g_xInjectV101CloseStuck)	OR
									GVL_Sim.g_xInjectV101ClosedSwitchOn;
	
	GVL_Io.g_xV102ClosedSwitch	:=	(tonV102Close.Q AND NOT GVL_Sim.g_xInjectV102Stuck)	OR
									GVL_Sim.g_xInjectV102ClosedSwitchOn;
	
END_IF
