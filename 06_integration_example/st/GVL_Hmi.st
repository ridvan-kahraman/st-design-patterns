(*==============================================================================
	Name		: GVL_Hmi
	Brief		: Operator Commands and Status of the Fill Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Operator Commands and Status of the Fill Station

(*
	The HMI Writes g_stCmd and Reads g_stStatus; It Never Writes GVL_Io
*)

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Operator Interface
	g_stCmd		: ST_FillStationCmd;	// Operator Commands (Written by the HMI)
	g_stStatus	: ST_FillStationStatus;	// Station Status (Written by PRG_Main)
	
END_VAR
