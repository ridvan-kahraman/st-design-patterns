(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the Contactors and the Suction Tank
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the Contactors and the Suction Tank

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
*)

PROGRAM PRG_Plant

VAR
	
	// Simulated Field Devices
	tonP101On	: TON;	// P101 Contactor Closing Delay
	tonP101Off	: TON;	// P101 Contactor Opening Delay
	tonM201On	: TON;	// M201 Contactor Closing Delay
	tonM201Off	: TON;	// M201 Contactor Opening Delay
	xP101Closed	: BOOL;	// P101 Contactor Closed
	xM201Closed	: BOOL;	// M201 Contactor Closed
	
END_VAR


// --- Plant Simulation of the Contactors and the Suction Tank ---

IF GVL_Sim.g_xEnable THEN
	
	// Each Contactor Follows Its Coil After the Feedback Delay
	tonP101On(
		IN	:= GVL_Io.g_xP101Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	tonP101Off(
		IN	:= NOT GVL_Io.g_xP101Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	tonM201On(
		IN	:= GVL_Io.g_xM201Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	tonM201Off(
		IN	:= NOT GVL_Io.g_xM201Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	IF tonP101On.Q THEN
		
		xP101Closed := TRUE;
		
	ELSIF tonP101Off.Q THEN
		
		xP101Closed := FALSE;
		
	END_IF
	
	IF tonM201On.Q THEN
		
		xM201Closed := TRUE;
		
	ELSIF tonM201Off.Q THEN
		
		xM201Closed := FALSE;
		
	END_IF
	
	// A Missing Feedback Never Comes, A Stuck Feedback Is Always Active
	GVL_Io.g_xP101Feedback	:=	(xP101Closed AND NOT GVL_Sim.g_xInjectP101NoFeedback)	OR
								GVL_Sim.g_xInjectP101FeedbackStuck;
	
	GVL_Io.g_xM201Feedback	:=	(xM201Closed AND NOT GVL_Sim.g_xInjectM201NoFeedback)	OR
								GVL_Sim.g_xInjectM201FeedbackStuck;
	
	// The Dry Run Switch Reads TRUE While Healthy
	GVL_Io.g_xT101AboveDryRun := NOT GVL_Sim.g_xInjectDryRun;
	
END_IF
