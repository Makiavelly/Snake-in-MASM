include snaka.inc

.code
start:
	invoke SetConsoleTitle,addr nameTitle
	;--------------------
	invoke GetStdHandle,STD_INPUT_HANDLE
	mov hStdIn,eax
	invoke GetStdHandle,STD_OUTPUT_HANDLE
	mov hStdOut,eax
	;--------------------
	invoke SetConsoleWindowSize,hStdOut,MAX_WIDTH,MAX_HEIGHT
	;--------------------
	invoke HideConsoleCursor,hStdOut
	;--------------------
	comment~invoke FindWindow,,addr nameTitle
	.if eax == 0
		invoke MessageBox,0,0,0,MB_OK
	.endif~
	invoke GetConsoleWindow
    mov hWind, eax
    ;--------------------
	invoke mciSendString,addr szOpenCommand,0,0,0
	invoke mciSendString,addr szPlayCommand,0,0,0
	invoke mciSendString,addr szPauseCommand,0,0,0
	;--------------------
	invoke Main
	;--------------------
	invoke mciSendString,addr szCloseCommand,0,0,0
	;--------------------
	xor eax,eax
	invoke ExitProcess,eax
;======================================================

Main proc

	invoke MainMenu,hStdIn,hStdOut
	;--------------------
	.while fCloseConsole == 0
		invoke GameInit,hStdOut
		;------------------------
		invoke mciSendString,addr szResumeCommand,0,0,0
		;------------------------
		.while fGameOver == 1
			invoke mciSendString,addr szStatusCommand,addr buff,256,0
			;invoke CmpStr,addr buff,addr szStoppedMsg
			.if eax == 1
				invoke mciSendString,addr szPlayCommand,0,0,0
			.endif
			invoke GameUpdate
			;---------------------
			invoke GameController
		.endw
		invoke mciSendString,addr szPauseCommand,0,0,0
		;------------------------
		invoke MainMenu,hStdIn,hStdOut
	.endw
	;--------------------
	invoke GoToXY,hStdOut,25,40
	ret
Main endp

CmpStr proc uses ebx esi edi lpStr1:DWORD,lpStr2:DWORD
	
	mov esi,lpStr1
	mov edi,lpStr2
	;--------------------
	xor eax,eax
	xor ebx,ebx
	;--------------------
@@For:
	mov al,byte ptr[esi]
	or al,al
	je @@EndCmp
	;--------------------
	mov bl,byte ptr[edi]
	or bl,bl
	jne @@Cmp
	;--------------------
	jmp @@No
@@Cmp:
	cmp al,bl
	jne @@No
	;--------------------
	inc esi
	inc edi
	;--------------------
	jmp @@For
@@EndCmp:
	mov bl,byte ptr[edi]
	or bl,bl
	jne @@No
	;--------------------
	inc al
	jmp @@Ret
@@No:
	xor al,al
	jmp @@Ret
	;--------------------
@@Ret:
	ret
CmpStr endp

end start