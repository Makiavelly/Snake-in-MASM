;===================================
;				Public				
;===================================

MainMenu		proto :DWORD,:DWORD

;===================================
;				Private				
;===================================
cleanConsole	proto :DWORD
GameOverMenu	proto
AboutMenu		proto

.data
	szCommand	db 27,"[2J",0 ;код очистки экрана консоли
	szStart		db "START",0
	szExit		db "EXIT",0
	szAbout		db "ABOUT",0
	szGameOver	db "GAME OVER",0
	szNoGO		db "         ",0
	szBack		db "Press ENTER to back to main menu",0
	szNoBack	db "                                ",0
	szAboutFile	db "about.txt",0
	
	
.code
MainMenu proc uses ebx esi edi hIn:DWORD,hOut:DWORD
	LOCAL choice:DWORD 
	LOCAL cStart:DWORD
	LOCAL cExit:DWORD
	LOCAL cAbout:DWORD
	;------------------------
	mov choice,1
	mov cStart,cWhite
	mov cExit,cBrown
	mov cAbout,cBrown
	;------------------------
	mov bKey,31h
	mov fCloseConsole,0
	;------------------------
	invoke cleanConsole,hOut
	;------------------------
	.while fCloseConsole == 0 && fGameOver == 0
		.while bKey != KEY_ENTER
			invoke SetConsoleTextAttribute,hOut,cStart
			;--------------------------
			invoke goToXY,hOut,37,18
			invoke printStr,addr szStart
			;--------------------------
			invoke SetConsoleTextAttribute,hOut,cExit
			;--------------------------
			invoke goToXY,hOut,37,20
			invoke printStr,addr szExit
			;--------------------------
			invoke SetConsoleTextAttribute,hOut,cAbout
			;--------------------------
			invoke goToXY,hOut,37,22
			invoke printStr,addr szAbout
			;--------------------------
			invoke KeyboardCheckPressed,hIn
			;--------------------------
			.if bKey == 'w' && choice == 2
				dec choice
				;----------------------------
				mov cStart,cWhite
				mov cExit,cBrown
				;----------------------------
				invoke ShellPlaySound,addr szPathSnd
			.elseif bKey == 'w' && choice == 3
				dec choice
				;----------------------------
				mov cExit,cWhite
				mov cAbout,cBrown
				;----------------------------
				invoke ShellPlaySound,addr szPathSnd
			.elseif bKey == 's' && choice == 1
				inc choice
				;----------------------------
				mov cExit,cWhite
				mov cStart,cBrown
				;----------------------------
				invoke ShellPlaySound,addr szPathSnd
			.elseif bKey == 's' && choice == 2
				inc choice
				;----------------------------
				mov cAbout,cWhite
				mov cExit,cBrown
				;----------------------------
				invoke ShellPlaySound,addr szPathSnd
			.endif
		.endw
		;---------------------------
		.if choice == 1
			mov fGameOver,1
		.elseif choice == 2
			mov fCloseConsole,1
		.elseif choice == 3
			invoke AboutMenu
		.endif
	.endw
	;------------------------
	invoke cleanConsole,hOut
	;------------------------
	mov bKey,31h
	ret
MainMenu endp

cleanConsole proc uses ebx esi edi hOut:DWORD
	LOCAL written:DWORD
	LOCAL OldMode:DWORD
	;------------------------
	invoke GetConsoleMode,hOut,addr OldMode
	mov eax,OldMode
	or eax,ENABLE_VIRTUAL_TERMINAL_PROCESSING
	;------------------------
	invoke SetConsoleMode,hOut,eax
	;------------------------
	invoke WriteConsole,hOut,addr szCommand,4,addr written,0
	;------------------------
	invoke SetConsoleMode,hOut,OldMode
	;------------------------
	ret
cleanConsole endp

AboutMenu proc uses ebx esi edi
	LOCAL hFile:DWORD
	LOCAL buffer[256]:BYTE
	LOCAL written:DWORD
	;-----------------------
	mov buffer[255],0h
	;-----------------------
	invoke cleanConsole,hStdOut
	;-----------------------
	invoke CreateFile,addr szAboutFile,GENERIC_READ,0,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0
	or eax,eax
	je @@Ret
	;---------------------------
	mov hFile,eax
	push eax
	;---------------------------
	invoke goToXY,hStdOut,0,0
	;---------------------------
	invoke SetConsoleTextAttribute,hStdOut,cLightRed
	lea ebx,buffer
@@While:
	invoke ReadFile,hFile,ebx,255,addr written,0
	;---------------------------
	mov ecx,written
	cmp ecx,255
	je @@Next
	;---------------------------
	or ecx,ecx
	je @@CloseFile
	;---------------------------
	mov byte ptr[ebx+ecx],0h
@@Next:
	invoke printStr,ebx
	jmp @@While
@@CloseFile:
	pop eax
	;-----------------------
	invoke CloseHandle,hFile
	;-----------------------
	invoke KeyboardCheckPressed,hStdIn
	;-----------------------
	invoke cleanConsole,hStdOut
	;-----------------------
	invoke ShellPlaySound,addr szPathSnd
	;-----------------------
@@Ret:
	ret
AboutMenu endp

GameOverMenu proc uses ebx esi edi
	
	invoke mciSendString,addr szPauseCommand,0,0,0
	;-----------------------
	invoke cleanConsole,hStdOut
	;-----------------------
	invoke ShellPlaySound,addr szFailSnd
	;-----------------------
	xor ebx,ebx
	;-----------------------
	mov edi,42
	;-----------------------
@@Do:
	invoke goToXY,hStdOut,35,ebx
	invoke printStr,addr szNoGO
	;-----------------------
	inc ebx
	invoke SetConsoleTextAttribute,hStdOut,cBrown
	invoke goToXY,hStdOut,35,ebx
	invoke printStr,addr szGameOver
	;-----------------------
	invoke goToXY,hStdOut,24,edi
	invoke printStr,addr szNoBack
	;-----------------------
	dec edi
	invoke SetConsoleTextAttribute,hStdOut,cWhite
	invoke goToXY,hStdOut,24,edi
	invoke printStr,addr szBack
	;-----------------------
	invoke Sleep,50
	cmp ebx,19
	jne @@Do
@@LO:
	invoke KeyboardCheckPressed,hStdIn
	cmp al,KEY_ENTER
	jne @@LO
	;-----------------------
	invoke ShellPlaySound,addr szPathSnd
	ret
GameOverMenu endp

printStr proc uses ebx esi edi lpszMsg:DWORD
	LOCAL written:DWORD
	;------------------------
	invoke GetStdHandle,STD_OUTPUT_HANDLE
	mov ebx,eax
	;------------------------
	invoke strLen,lpszMsg
	;------------------------
	mov ecx,eax
	;------------------------
	invoke WriteConsole,ebx,lpszMsg,ecx,addr written,0
	ret
printStr endp

strLen proc uses ebx esi edi lpszMsg:DWORD
	mov esi,lpszMsg
	xor eax,eax
@@For:
	cmp byte ptr[esi],0h
	je @@Ret
	;-----------------------
	inc eax
	inc esi
	jmp @@For
	;-----------------------
@@Ret:
	ret
strLen endp

OutputNum proc uses ebx esi edi num:DWORD,x:DWORD,y:DWORD
	LOCAL buf[2]:BYTE
	;-----------------------
	mov buf[1],0h
	;-----------------------
	invoke SetConsoleTextAttribute,hStdOut,cLightGreen
	;-----------------------
	cmp num,0
	jne @@Next
	invoke goToXY,hStdOut,x,y
	mov buf[0],48
	invoke printStr,addr buf
	jmp @@Ret
@@Next:
	lea esi,buf
	mov eax,num
	mov bl,10
@@For:
	;invoke MessageBox,0,0,0,MB_OK
	push eax
	invoke goToXY,hStdOut,x,y
	pop eax
	;-----------------------
	or al,al
	je @@Ret
	;-----------------------
	div bl
	;-----------------------
	mov cl,ah
	add cl,48
	mov byte ptr[esi],cl
	;-----------------------
	push eax
	invoke printStr,esi
	pop eax
	;-----------------------
	and ax,0FFh
	dec x
	jmp @@For
	;-----------------------
@@Ret:	
	ret
OutputNum endp

RangedRand proc uses ebx edx edi esi dwLowLim:WORD,dwUpLim:WORD
	
	mov si,dwUpLim
	mov di, dwLowLim
	;------------------------
	sub si,di
	add si,1
	;------------------------
	invoke timeGetTime
	;------------------------
	xor edx,edx
	div si
	;------------------------
	add dx,di
	movzx eax,dx
	;------------------------
	ret
RangedRand endp

