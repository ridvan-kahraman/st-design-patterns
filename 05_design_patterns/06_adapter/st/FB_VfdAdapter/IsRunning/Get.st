(*==============================================================================
	Name		: Get
	Brief		: Read Running Bit Without Fault Bit of the Status Word
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Read Running Bit Without Fault Bit of the Status Word

VAR
	
END_VAR


// --- Read Running Bit Without Fault Bit of the Status Word ---

// A Faulted Drive Does Not Count As Running, Even If the Running Bit Is Still Set
IsRunning := l_fbDrive.o_wStatusWord.1 AND NOT l_fbDrive.o_wStatusWord.3;
