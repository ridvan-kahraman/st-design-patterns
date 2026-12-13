(*==============================================================================
	Name		: Push
	Brief		: Add A Command at the End, FALSE If Full Or Refused
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Add A Command at the End, FALSE If Full Or Refused

METHOD Push : BOOL

VAR_INPUT
	
	i_stCommand	: ST_Command;	// Command to Add
	
END_VAR

VAR
	
	l_eSlot		: EN_QueueSlot;	// Slot Loop Variable
	l_xParamOk	: BOOL;			// Parameter Inside Its Range
	
END_VAR


// --- Parameter Check at the Door: A Bad Command Never Reaches the Executor ---

CASE i_stCommand.eType OF
	
	EN_CommandType.StartPump:
		
		l_xParamOk	:=	(i_stCommand.rParameter > REAL#0.0)	AND
						(i_stCommand.rParameter <= c_rSpeedMax);
		
	EN_CommandType.Wait:
		
		l_xParamOk	:=	(i_stCommand.rParameter > REAL#0.0)	AND
						(i_stCommand.rParameter <= c_rWaitMax);
	
ELSE
	
	// The Other Commands Have No Parameter
	l_xParamOk := TRUE;
	
END_CASE



// --- Add A Command at the End, FALSE If Full Or Refused ---

Push := FALSE;

IF l_uiCount >= c_uiSize THEN
	
	l_udiLost := l_udiLost + UDINT#1;
	
ELSIF i_stCommand.eType = EN_CommandType.None THEN
	
	// Empty Entry: Nothing to Add
	Push := FALSE;
	
ELSIF NOT l_xParamOk THEN
	
	l_udiRejected := l_udiRejected + UDINT#1;
	
ELSE
	
	// The First Empty Slot Is the End of the Queue
	FOR l_eSlot := EN_QueueSlot.Slot0 TO EN_QueueSlot.Slot7 DO
		
		IF NOT Push AND (l_astBuffer[l_eSlot].eType = EN_CommandType.None) THEN
			
			l_astBuffer[l_eSlot]	:= i_stCommand;
			l_uiCount				:= l_uiCount + UINT#1;
			Push					:= TRUE;
			
		END_IF
		
	END_FOR
	
END_IF
