(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR RETAIN
	
	// Totalizers, Retained So A Warm Restart Keeps the Sums
	fbFT101	: FB_FlowTotalizer;	// Totalizer Filling Line 1
	fbFT102	: FB_FlowTotalizer;	// Totalizer Filling Line 2
	
END_VAR

VAR
	
	// Simulated Filling Lines
	xLine1Running	: BOOL;				// Filling Line 1 Running
	xLine2Running	: BOOL;				// Filling Line 2 Running
	rLine1Flow		: REAL := 120.0;	// Filling Line 1 Flow (l/min)
	rLine2Flow		: REAL := 60.0;		// Filling Line 2 Flow (l/min)
	xResetBatches	: BOOL;				// Reset Both Batch Volumes
	
	// Results
	lrLine1Batch	: LREAL;	// Filling Line 1 Batch Volume (l)
	lrLine2Batch	: LREAL;	// Filling Line 2 Batch Volume (l)
	
END_VAR


// --- Two Instances of One FB: Each Keeps Its Own Hidden State ---

fbFT101(
	i_xEnable		:= xLine1Running,
	i_rFlowRate		:= rLine1Flow,
	i_xReset		:= xResetBatches,
	o_lrBatchVolume	=> lrLine1Batch);

fbFT102(
	i_xEnable		:= xLine2Running,
	i_rFlowRate		:= rLine2Flow,
	i_xReset		:= xResetBatches,
	o_lrBatchVolume	=> lrLine2Batch);
