(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Filling Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Filling Station

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Inlet Valve V101
	g_xV101OpenSwitch	: BOOL;	// Inlet Valve V101 Open Switch
	g_xV101ClosedSwitch	: BOOL;	// Inlet Valve V101 Closed Switch
	g_xV101Coil			: BOOL;	// Inlet Valve V101 Coil
	
	// Drain Valve V102
	g_xV102ClosedSwitch	: BOOL;	// Drain Valve V102 Closed Switch
	g_xV102Coil			: BOOL;	// Drain Valve V102 Coil
	
	// Vent Damper D103
	g_xD103OpenCoil		: BOOL;	// Vent Damper D103 Open Coil
	g_xD103CloseCoil	: BOOL;	// Vent Damper D103 Close Coil
	
END_VAR
