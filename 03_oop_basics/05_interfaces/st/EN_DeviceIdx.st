(*==============================================================================
	Name		: EN_DeviceIdx
	Brief		: Device Index In the Station Device List
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Device Index In the Station Device List

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_DeviceIdx :
(
	
	Conveyor	:=	1,	// Conveyor C301
	Mixer		:=	2,	// Mixer M301
	DosingPump	:=	3	// Dosing Pump P302
	
)USINT;
END_TYPE
