(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the Process Signals
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the Process Signals

(*
	Writes Only GVL_Io Inputs; Switched by GVL_Sim.g_xEnable
*)

PROGRAM PRG_Plant


// --- Plant Simulation of the Process Signals ---

IF GVL_Sim.g_xEnable THEN
	
	// Analog Values Come From the Simulation List
	GVL_Io.g_rLevel			:= GVL_Sim.g_rLevel;
	GVL_Io.g_rAirPressure	:= GVL_Sim.g_rAirPressure;
	
	// Safety and Fault Signals Read TRUE While Healthy
	GVL_Io.g_xPumpOverloadOk	:= NOT GVL_Sim.g_xInjectOverload;
	GVL_Io.g_xFilterClean		:= NOT GVL_Sim.g_xInjectFilterDirty;
	GVL_Io.g_xEmergencyStopOk	:= NOT GVL_Sim.g_xInjectEmergencyStop;
	
END_IF
