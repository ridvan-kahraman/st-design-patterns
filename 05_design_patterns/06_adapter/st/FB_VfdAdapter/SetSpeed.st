(*==============================================================================
	Name		: SetSpeed
	Brief		: Translate Percent to Tenths of A Hertz
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Translate Percent to Tenths of A Hertz

METHOD SetSpeed

VAR_INPUT
	
	i_rPercent	: REAL;	// Speed (0 - 100 %)
	
END_VAR


// --- Translate Percent to Tenths of A Hertz ---

// Clamp to the Drive Maximum, So A Larger i_rMaxFrequency Cannot Ask for More Than the Drive Runs
o_iFrequencyTenths := REAL_TO_INT(LIMIT(REAL#0.0, LIMIT(REAL#0.0, i_rPercent, REAL#100.0) * i_rMaxFrequency / REAL#10.0, c_rDriveMaxTenths));
