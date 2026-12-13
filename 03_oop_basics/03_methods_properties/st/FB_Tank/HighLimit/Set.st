(*==============================================================================
	Name		: Set
	Brief		: Write High Level Limit In Percent
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Write High Level Limit In Percent

VAR
	
END_VAR


// --- Write High Level Limit In Percent ---

HighLimit		:= LIMIT(REAL#0.0, HighLimit, REAL#100.0);
l_rHighLimit	:= HighLimit;
