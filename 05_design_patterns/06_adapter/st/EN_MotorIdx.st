(*==============================================================================
	Name		: EN_MotorIdx
	Brief		: Motor Index In the Motor List
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Motor Index In the Motor List

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_MotorIdx :
(
	
	FeedPump	:=	1,	// Feed Pump P101
	Mixer		:=	2	// Mixer M101
	
)USINT;
END_TYPE
