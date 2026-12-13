(*==============================================================================
	Name		: GVL_Sim
	Brief		: Plant Simulation Switch and Fault Injection
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation Switch and Fault Injection

(*
	Read Only by PRG_Plant; Control Code Never Reads This List
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Simulation Switch
	g_xEnable		: BOOL := TRUE;		// Plant Simulation Active (FALSE on Real Hardware)
	g_tValveTravel	: TIME := T#500MS;	// Valve Travel Time Between the Ends
	
	// Fault Injection
	g_xInjectOverload			: BOOL;	// Trip the P101 Overload Relay
	g_xInjectEmergencyStop		: BOOL;	// Press the Emergency Stop
	g_xInjectHighHigh			: BOOL;	// Trip the LSHH101 Float Switch
	g_xInjectLevelWireBreak		: BOOL;	// Drive LT101 Below Its Range
	g_xInjectLevelHigh			: BOOL;	// LT101 Reads 90 % (Level High Warning)
	g_xInjectV101Stuck			: BOOL;	// V101 Open Switch Never Comes
	g_xInjectV101CloseStuck		: BOOL;	// V101 Closed Switch Never Comes
	g_xInjectV102Stuck			: BOOL;	// V102 Closed Switch Never Comes
	g_xInjectV101OpenSwitchOn	: BOOL;	// V101 Open Switch Always Active
	g_xInjectV101ClosedSwitchOn	: BOOL;	// V101 Closed Switch Always Active
	g_xInjectV102ClosedSwitchOn	: BOOL;	// V102 Closed Switch Always Active
	g_xInjectNoInflow			: BOOL;	// Pump Runs, Level Does Not Rise
	g_xInjectDrainBlocked		: BOOL;	// V102 Open, Level Does Not Fall
	
END_VAR
