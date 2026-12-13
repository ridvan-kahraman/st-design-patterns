(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Debounce Filters
	fbLevelSwitch	: FB_Debounce;	// Tank T100 Float Switch, Slow Return Against Waves
	fbDoorSwitch	: FB_Debounce;	// Cabinet Door Switch, Fast Response
	
	// Raw and Filtered Signals, TRUE = Healthy (Wired Fail Safe)
	xLevelBelowHighRaw	: BOOL;	// Raw Float Switch, TRUE = Level Below High
	xDoorClosedRaw		: BOOL;	// Raw Door Switch, TRUE = Door Closed
	xLevelBelowHigh		: BOOL;	// Filtered Float Switch
	xDoorClosed			: BOOL;	// Filtered Door Switch
	
	// Filter Times, Set per Instance
	tLevelOnDelay	: TIME := T#1S;		// Level Must Stay Below High This Long Before It Counts As Healthy
	tLevelOffDelay	: TIME := T#200MS;	// Level Above High This Long Trips the Signal
	tDoorDelay		: TIME := T#20MS;	// Door Filter Time, Both Directions
	
END_VAR


// --- Fail Safe Signals: After a Start the Filtered Output Is FALSE (Tripped) Until the on Delay Has Passed ---

fbLevelSwitch(
	i_xRaw		:= xLevelBelowHighRaw,
	i_tOnDelay	:= tLevelOnDelay,
	i_tOffDelay	:= tLevelOffDelay,
	o_xOut		=> xLevelBelowHigh);

fbDoorSwitch(
	i_xRaw		:= xDoorClosedRaw,
	i_tOnDelay	:= tDoorDelay,
	i_tOffDelay	:= tDoorDelay,
	o_xOut		=> xDoorClosed);
