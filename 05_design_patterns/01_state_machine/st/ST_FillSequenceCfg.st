(*==============================================================================
	Name		: ST_FillSequenceCfg
	Brief		: Levels, Settle Time and Step Timeouts of the Fill Sequence
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Levels, Settle Time and Step Timeouts of the Fill Sequence

(*
	Checked by FB_FillSequence Every Cycle: Empty Level 0 - 10 %, Batch Level Above the Empty Level and at Most 95 %, Every Time Above 0
*)

TYPE ST_FillSequenceCfg :
STRUCT
	
	rEmptyLevel			: REAL := 2.0;		// Tank Counts As Empty Below This Level (%)
	rBatchLevel			: REAL := 60.0;		// Level to Fill to (%)
	tSettleTime			: TIME := T#1S;		// Settling Time
	tPreDrainTimeout	: TIME := T#10S;	// Max Time In PreDrain
	tFillTimeout		: TIME := T#10S;	// Max Time In Filling
	tDrainTimeout		: TIME := T#10S;	// Max Time In Draining
	
END_STRUCT
END_TYPE
