(*==============================================================================
	Name		: EN_ControlStrategy
	Brief		: Operator Selection of the Control Algorithm
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Operator Selection of the Control Algorithm

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_ControlStrategy :
(
	
	None			:=	0,	// No Algorithm: Heater Off
	OnOff			:=	1,	// On Off With Hysteresis
	Proportional	:=	2	// Proportional
	
)USINT;
END_TYPE
