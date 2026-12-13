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
	
	// Station Devices
	fbConveyor	: FB_Conveyor;		// Conveyor C301
	fbMixer		: FB_Mixer;			// Mixer M301
	fbDosing	: FB_DosingPump;	// Dosing Pump P302
	xDoorClosed	: BOOL;				// Mixer Guard Door Closed
	
	// Device List
	aitfDevices	: ARRAY[EN_DeviceIdx.Conveyor..EN_DeviceIdx.DosingPump] OF I_Device;	// Station Devices Seen Through the Interface
	eDevice		: EN_DeviceIdx;															// Device Loop Variable
	uiRunning	: UINT;																	// Devices Running
	uiRefused	: UINT;																	// Devices That Refused to Start
	
	// Operator Commands
	xStartAll	: BOOL;		// Start All Devices
	xStopAll	: BOOL;		// Stop All Devices
	rtStartAll	: R_TRIG;	// Edge of Start All
	rtStopAll	: R_TRIG;	// Edge of Stop All
	
END_VAR


// --- Cyclic Calls First: the Methods Below See This Cycle's Inputs ---

fbConveyor();

fbMixer(
	i_xDoorClosed	:= xDoorClosed);

fbDosing();



// --- An FB Instance Converts to Its Interface by Plain Assignment ---

aitfDevices[EN_DeviceIdx.Conveyor]		:= fbConveyor;
aitfDevices[EN_DeviceIdx.Mixer]			:= fbMixer;
aitfDevices[EN_DeviceIdx.DosingPump]	:= fbDosing;

rtStartAll(
	CLK	:= xStartAll);

rtStopAll(
	CLK	:= xStopAll);

IF rtStartAll.Q THEN
	
	uiRefused := 0;
	
	FOR eDevice := EN_DeviceIdx.Conveyor TO EN_DeviceIdx.DosingPump DO
		
		IF NOT aitfDevices[eDevice].Start() THEN
			
			uiRefused := uiRefused + UINT#1;
			
		END_IF
		
	END_FOR
	
END_IF

IF rtStopAll.Q THEN
	
	FOR eDevice := EN_DeviceIdx.Conveyor TO EN_DeviceIdx.DosingPump DO
		
		aitfDevices[eDevice].Stop();
		
	END_FOR
	
END_IF

uiRunning := FN_CountRunning(
	io_aitfDevices	:= aitfDevices);
