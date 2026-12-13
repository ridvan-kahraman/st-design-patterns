(*==============================================================================
	Name		: FN_CountRunning
	Brief		: Count Running Devices Through the Interface
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Count Running Devices Through the Interface

FUNCTION FN_CountRunning : UINT

VAR_IN_OUT
	
	io_aitfDevices	: ARRAY[EN_DeviceIdx.Conveyor..EN_DeviceIdx.DosingPump] OF I_Device;	// Devices to Check
	
END_VAR

VAR
	
	l_eDevice	: EN_DeviceIdx;	// Device Loop Variable
	
END_VAR


// --- Count Running Devices Through the Interface ---

FN_CountRunning := 0;

// The Function Knows Only the Interface, Not the FB Types
FOR l_eDevice := EN_DeviceIdx.Conveyor TO EN_DeviceIdx.DosingPump DO
	
	IF io_aitfDevices[l_eDevice] <> UDINT#0 THEN
		
		IF io_aitfDevices[l_eDevice].IsRunning THEN
			
			FN_CountRunning := FN_CountRunning + UINT#1;
			
		END_IF
		
	END_IF
	
END_FOR
