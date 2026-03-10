inkey macro
	LOCAL mExit, nOut, lpOldMode, hStdIn
	.data
		mExit 		db "Enter something to continue...",0
	.data?
		nOut 		db ?
		lpOldMode	dd ?
		hStdIn		dd ?
	.code	
		invoke GetStdHandle,STD_OUTPUT_HANDLE
		invoke WriteConsole,eax,offset mExit,sizeof mExit,offset nOut,0
		;-------------------
		invoke GetStdHandle,STD_INPUT_HANDLE
		mov hStdIn,eax
		invoke GetConsoleMode,eax,addr lpOldMode
		mov eax,lpOldMode
		and eax, NOT ENABLE_LINE_INPUT
		and eax, NOT ENABLE_ECHO_INPUT
		invoke SetConsoleMode,hStdIn,eax
		;-------------------
		invoke ReadConsole,hStdIn,offset mExit,1,addr nOut,0
		;-------------------
		invoke SetConsoleMode,hStdIn,lpOldMode
endm

CTEXT MACRO y:VARARG 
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
ENDM
