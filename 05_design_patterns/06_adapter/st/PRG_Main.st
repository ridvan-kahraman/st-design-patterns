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
	
	// Motors
	fbFeedPump	: FB_VfdAdapter;												// Feed Pump P101 on the Legacy Drive
	fbMixer		: FB_DirectStarter;												// Mixer M101 With Contactor
	aitfMotors	: ARRAY[EN_MotorIdx.FeedPump..EN_MotorIdx.Mixer] OF I_Motor;	// Both Motors Seen Through One Interface
	eMotor		: EN_MotorIdx;													// Motor Loop Variable
	uiRunning	: UINT;															// Motors Running
	uiFaulted	: UINT;															// Motors With A Fault
	
	// Operator Commands
	xRun	: BOOL;			// Run All Motors
	rSpeed	: REAL := 75;	// Speed Request (%)
	xReset	: BOOL;			// Reset Motor Faults (Rising Edge)
	rtRun	: R_TRIG;		// Rising Edge of Run
	ftRun	: F_TRIG;		// Falling Edge of Run
	rtReset	: R_TRIG;		// Edge of Reset
	
END_VAR


// --- Station Code Uses Only I_Motor, the Adapter Hides the Control Word ---

aitfMotors[EN_MotorIdx.FeedPump]	:= fbFeedPump;
aitfMotors[EN_MotorIdx.Mixer]		:= fbMixer;

rtRun(
	CLK	:= xRun);

ftRun(
	CLK	:= xRun);

rtReset(
	CLK	:= xReset);

// Start and Stop Only on Edges, So A Reset Never Restarts A Motor by Itself
uiRunning	:= 0;
uiFaulted	:= 0;

FOR eMotor := EN_MotorIdx.FeedPump TO EN_MotorIdx.Mixer DO
	
	aitfMotors[eMotor].SetSpeed(
		i_rPercent	:= rSpeed);
	
	IF rtReset.Q THEN
		
		aitfMotors[eMotor].Reset();
		
	END_IF
	
	IF rtRun.Q THEN
		
		aitfMotors[eMotor].Start();
		
	ELSIF ftRun.Q THEN
		
		aitfMotors[eMotor].Stop();
		
	END_IF
	
	IF aitfMotors[eMotor].IsRunning THEN
		
		uiRunning := uiRunning + UINT#1;
		
	END_IF
	
	IF aitfMotors[eMotor].HasFault THEN
		
		uiFaulted := uiFaulted + UINT#1;
		
	END_IF
	
END_FOR



// --- Cyclic Calls: Commands Above Go Out This Cycle ---

fbFeedPump(
	io_stTelegram	:= GVL_Io.g_stP101Telegram);

fbMixer(
	i_xFeedback		:= GVL_Io.g_xM101Feedback,
	o_xContactor	=> GVL_Io.g_xM101Contactor);
