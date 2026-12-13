(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Fill Sequence
	fbSequence	: FB_FillSequence;		// Batch Fill Sequence of Tank T100
	stCfg		: ST_FillSequenceCfg;	// Levels, Settle Time and Step Timeouts
	
	// Operator Commands, Edges Are Taken Inside the Sequence
	xStart	: BOOL;	// Start A Batch
	xHold	: BOOL;	// Hold the Batch
	xResume	: BOOL;	// Resume the Held Batch
	xStop	: BOOL;	// Stop the Batch
	xReset	: BOOL;	// Reset the Fault
	
END_VAR


// --- Commands and the Call Only; the Sequence Writes the Valves ---

fbSequence(
	i_xStart			:= xStart,
	i_xHold				:= xHold,
	i_xResume			:= xResume,
	i_xStop				:= xStop,
	i_xReset			:= xReset,
	i_rLevel			:= GVL_Io.g_rLevel,
	i_xLevelSignalOk	:= GVL_Io.g_xLevelSignalOk,
	i_stCfg				:= stCfg,
	o_xInletValve		=> GVL_Io.g_xInletValve,
	o_xDrainValve		=> GVL_Io.g_xDrainValve);
