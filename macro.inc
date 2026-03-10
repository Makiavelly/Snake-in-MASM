inkey macro hStdIn:REQ,hStdOut:REQ
	LOCAL mExit, nOut, OldMode
	.data
		mExit 		db "Enter something to continue...",0
	.data?
		nOut 		db ?
		OldMode		dd ?
	.code	
		invoke WriteConsole,hStdOut,offset mExit,sizeof mExit,offset nOut,0
		;-------------------
		invoke GetConsoleMode,hStdIn,addr OldMode
		mov eax,OldMode
		and eax, NOT ENABLE_LINE_INPUT
		and eax, NOT ENABLE_ECHO_INPUT
		invoke SetConsoleMode,hStdIn,eax
		;-------------------
		invoke ReadConsole,hStdIn,offset mExit,1,addr nOut,0
		;-------------------
		invoke SetConsoleMode,hStdIn,OldMode
endm

CTEXT macro y:VARARG 
	LOCAL sym, dummy 
	dummy EQU $	;; MASM error fix 
	CONST segment 
		IFIDNI <y>,<> 
			sym db 0 
		ELSE 
			sym db y,0 
		ENDIF 
	CONST ends 
	EXITM <OFFSET sym> 
endm




