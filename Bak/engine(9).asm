
GameInit					proto :DWORD
GameUpdate					proto
GameOver					proto
DrawLevel					proto :DWORD,:DWORD
KeyboardCheckPressed		proto :DWORD
KeyboardCheck				proto
ShellPlaySound				proto :DWORD
CheckPosition				proto :DWORD,:DWORD
GameController				proto
KeyEvent					proto
DrawEvent					proto
DrawScore					proto
DrawPanel					proto
StepEvent					proto
WindowEvent					proto

.const
	KEY_ENTER		equ 13
	KEY_ESCAPE		equ 27
	STOP			equ 30h

.data
	scoreOld		dd 0
	score			dd 0
	nLevel			db 1
	szNameFsLvl		db "level_1.txt",0
	szSpace			db 20h,0
	szPAUSE			db "PAUSE",0
	szPause			db "pause",0
	szNoPause		db "     ",0

.code
KeyboardCheckPressed proc uses ebx esi edi hIn:DWOrd
	LOCAL OldMode:DWORD
	LOCAL buf:DWORD
	LOCAL nOut:DWORD
	;------------------------
	invoke FlushConsoleInputBuffer,hIn
	;------------------------
	invoke GetConsoleMode,hIn,addr OldMode
	mov eax,OldMode
	and eax, NOT ENABLE_LINE_INPUT
	and eax, NOT ENABLE_ECHO_INPUT
	invoke SetConsoleMode,hIn,eax
	;-------------------
	invoke ReadConsole,hIn,addr buf,1,addr nOut,0
	;-------------------
	invoke SetConsoleMode,hIn,OldMode
	;------------------------
	mov eax,buf
	mov bKey,al
	;------------------------
	ret
KeyboardCheckPressed endp

ShellPlaySound proc uses ebx esi edi lpName:DWORD
	
	invoke PlaySound,lpName,0,SND_FILENAME or SND_ASYNC
	;-----------------------
	ret

ShellPlaySound endp

GameController proc uses ebx esi edi
	
	invoke KeyEvent
	;-----------------------
	invoke DrawEvent
	;-----------------------
	invoke StepEvent
	;-----------------------
	;invoke WindowEvent
	;-----------------------
	ret
GameController endp

GameInit proc uses ebx esi edi hOut:DWORD
	
	movzx eax,nLevel
	invoke DrawLevel,hOut,eax
	;-----------------------
	or eax,eax
	je @@Error
	;-----------------------
	invoke DrawPanel
	;-----------------------
	invoke SetConsoleTextAttribute,hStdOut,cLightGreen
	invoke GoToXY,hStdOut,1,36
	invoke PrintStr,CTEXT("Score:")
	;-----------------------
	mov score,0
	mov scoreOld,0
	;-----------------------
	invoke OutputNum,hStdOut,score,9,36
	;-----------------------
	invoke CreateSnake
	;-----------------------
	invoke DrawSnake,hOut,snake.x,snake.y
	;-----------------------
	invoke CreateFruit
	;-----------------------
@@Ret:
	ret
@@Error:
	mov fCloseConsole,1
	mov fGameOver,0
	;-----------------------
	invoke GoToXY,hOut,32,19
	invoke SetConsoleTextAttribute,hOut,cBrown
	invoke PrintStr,CTEXT("Load File failed")
	;-----------------------
	invoke Sleep,2000
	;-----------------------
	jmp @@Ret
GameInit endp

GameUpdate proc uses ebx esi edi
	LOCAL x:DWORD
	LOCAL y:DWORD
	LOCAL xPrev:DWORD
	LOCAL yPrev:DWORD
	LOCAL xTemp:DWORD
	LOCAL yTemp:DWORD
	;-----------------------
	inc speedCount
	;-----------------------
	mov eax,speedCount
	.if eax >= snake.speed
		mov eax,snake.x
		mov x,eax
		;----------------------
		mov eax,snake.y
		mov y,eax
		;----------------------
		.if nTail > 0
			lea esi,tail
			;------------------
			mov eax,dword ptr[esi]
			mov xPrev,eax
			;------------------
			mov eax,dword ptr[esi+4]
			mov yPrev,eax
			;------------------
			mov eax,x
			mov dword ptr[esi],eax
			;------------------
			mov eax,y
			mov dword ptr[esi+4],eax
			;------------------
			invoke GoToXY,hStdOut,xPrev,yPrev
			invoke PrintStr,addr szSpace
			;------------------
			xor ebx,ebx
			inc ebx
			add esi,sizeof TAIL
		@@For:
			cmp ebx,nTail
			jge @@Next
			;----------------------
			mov eax,dword ptr[esi]
			mov xTemp,eax
			mov eax,dword ptr[esi+4]
			mov yTemp,eax
			;----------------------
			invoke GoToXY,hStdOut,xTemp,yTemp
			invoke PrintStr,addr szSpace
			;----------------------
			mov eax,xPrev
			mov dword ptr[esi],eax
			mov eax,yPrev
			mov dword ptr[esi+4],eax
			;----------------------
			mov eax,xTemp
			mov xPrev,eax
			mov eax,yTemp
			mov yPrev,eax
			;----------------------
			inc ebx
			add esi,sizeof TAIL
			jmp @@For
		.endif
		@@Next:
		;-------------------
		invoke GoToXY,hStdOut,snake.x,snake.y
		invoke PrintStr,addr szSpace
		;-------------------
		.if snake.direction == 'W'
			dec y
			invoke CheckPosition,x,y
			;---------------------
			.if al == ' ' || al == 1h || al == 2h
				dec snake.y
			.elseif al == '#'
				mov snake.direction,STOP
			.endif
		.elseif snake.direction == 'S'
			inc y
			invoke CheckPosition,x,y
			;---------------------
			.if al == ' ' || al == 1h || al == 2h
				inc snake.y
			.elseif al == '#'
				mov snake.direction,STOP
			.endif
		.elseif snake.direction == 'A'
			dec x
			invoke CheckPosition,x,y
			;---------------------
			.if al == ' ' || al == 1h || al == 2h
				dec snake.x
			.elseif al == '#'
				mov snake.direction,STOP
			.endif
		.elseif snake.direction == 'D'
			inc x
			invoke CheckPosition,x,y
			;---------------------
			.if al == ' ' || al == 1h || al == 2h
				inc snake.x
			.elseif al == '#'
				mov snake.direction,STOP
			.endif
		.endif
		;-------------------
		mov speedCount,0
		;-------------------
		;-----------------------------------------------
		;				Catching a fruit
		;-----------------------------------------------
		mov eax,snake.x
		mov ebx,snake.y
		;-------------------
		.if eax == fruit.x && ebx == fruit.y
			.if nTail < MAX_TAIL
				add nTail,1
				add nPickup,1
				;------------------------
				invoke CreateFruit
				;------------------------
				add score,1
				;------------------------
				invoke ShellPlaySound,addr szMeSnd
			.endif
		.endif
	.endif
	;-----------------------
	ret
GameUpdate endp

GamePause proc uses ebx esi edi
	
@@Pause:
	invoke SetConsoleTextAttribute,hStdOut,cLightCyan
	;-----------------------
	invoke GoToXY,hStdOut,36,18
	invoke PrintStr,addr szPAUSE
	;-----------------------
	invoke Sleep,250
	;-----------------------
	invoke SetConsoleTextAttribute,hStdOut,cLightGreen
	;-----------------------
	invoke GoToXY,hStdOut,36,18
	invoke PrintStr,addr szPause
	;-----------------------
	invoke Sleep,250
	;-----------------------
	invoke KeyboardCheck
	;-----------------------
	cmp al,'P'
	jne @@Pause
	;-----------------------
	invoke GoToXY,hStdOut,36,18
	invoke PrintStr,addr szNoPause
	;-----------------------
	ret
GamePause endp

WindowEvent proc 
	LOCAL msg:MSG
	
	invoke GetMessage,addr msg,hWind,0,0
	.if eax != 0
		invoke MessageBox,0,0,0,MB_OK
	.endif
	.if msg.message == MM_MCINOTIFY
		invoke MessageBox,0,0,0,MB_OK
		;.if msg.wParam == MCI_NOTIFY_SUCCESSFUL
			invoke mciSendString, addr szPlayCommand,0,0,hWind
		;.endif
	.endif
	;-----------------------
	invoke TranslateMessage,addr msg
	invoke DispatchMessage,addr msg
	;-----------------------
	ret
WindowEvent endp

StepEvent proc uses ebx esi edi
	
	.if nPickup == SPD_STEP
		mov nPickup,0
		;-----------------
		dec snake.speed
		;-----------------
		.if snake.speed <= 0
			mov snake.speed,MAX_SPEED
		.endif
	.endif
	;----------------------
	.if snake.direction == STOP
	@@GameOver:
		mov fGameOver,0
		;-------------------
		invoke GameOverMenu
		;-------------------
		jmp @@Ret
	.endif
	;-----------------------------------------------
	;				Catching a tail
	;-----------------------------------------------
	.if nTail > 0
		lea esi,tail
		xor ebx,ebx
	@@For:
		cmp ebx,nTail
		jge @@Ret
		;-----------------------
		mov eax,dword ptr[esi]
		mov edx,dword ptr[esi+4]
		;-----------------------
		.if eax == snake.x && edx == snake.y
			jmp @@GameOver
		.endif
		;-----------------------
		inc ebx
		add esi,sizeof TAIL
		jmp @@For
		;-----------------------
	.endif
@@Ret:
	invoke Sleep,MAX_STEP
	ret
StepEvent endp

KeyEvent proc uses ebx esi edi
	
	invoke KeyboardCheck
	;-----------------------
	.if bKey == KEY_ESCAPE
		mov fGameOver,0
		mov fCloseConsole,1
	.elseif bKey == 'P'
		invoke GamePause
	.elseif bKey == 'W' || bKey == 'S' || bKey == 'A' || bKey == 'D'
		mov al,bKey
		mov snake.direction,al
	.endif
	;-----------------------
	ret
KeyEvent endp

DrawEvent proc uses ebx esi edi
	
	.if nTail > 0
		invoke DrawTail
	.endif
	;-----------------------
	invoke DrawSnake,hStdOut,snake.x,snake.y
	;-----------------------
	invoke DrawFruit
	;-----------------------
	invoke DrawScore
	;-----------------------
	ret
DrawEvent endp

KeyboardCheck proc uses ebx esi edi
	LOCAL inputRecord:INPUT_RECORD
	LOCAL numEventsRead:DWORD
	;-----------------------
	mov bKey,31h
	;-----------------------
	invoke PeekConsoleInput,hStdIn,addr inputRecord,1,addr numEventsRead
	;-----------------------
	.if numEventsRead > 0
		invoke ReadConsoleInput,hStdIn,addr inputRecord,1,addr numEventsRead
		;-------------------------
		.if inputRecord.EventType == KEY_EVENT
			.if inputRecord.Event.bKeyDown != 0
				movzx eax, inputRecord.Event.wVirtualKeyCode
				mov bKey,al
			.endif
		.endif
	.endif
	ret
KeyboardCheck endp

DrawScore proc uses ebx esi edi
	
	mov ebx,score
	;-----------------------
	.if ebx > scoreOld
		invoke OutputNum,hStdOut,ebx,9,36
		;--------------------
		mov scoreOld,ebx
	.endif
	;-----------------------
	ret
DrawScore endp

DrawPanel proc uses ebx esi edi
	
	invoke SetConsoleTextAttribute,hStdOut,cPanel
	;-----------------------
	invoke goToXY,hStdOut,21,36
	;-----------------------
	invoke printStr,CTEXT("Esc - back to menu, P - pause the game")
	;-----------------------
	ret
DrawPanel endp

DrawLevel proc uses ebx esi edi hOut:DWORD,nLvl:DWORD
	LOCAL hFile:DWORD
	LOCAL buffer[256]:BYTE
	LOCAL written:DWORD
	;-----------------------
	mov buffer[255],0h
	;-----------------------
	.if nLvl == 1
		invoke CreateFile,addr szNameFsLvl,GENERIC_READ,0,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0
		or eax,eax
		je @@Ret
		;---------------------------
		mov hFile,eax
		push eax
		;---------------------------
		invoke GoToXY,hOut,0,0
		;---------------------------
		invoke SetConsoleTextAttribute,hOut,cYellow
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
		invoke PrintStr,ebx
		jmp @@While
@@CloseFile:
	pop eax
	;-----------------------
	invoke CloseHandle,hFile
	;-----------------------
	inc eax
	.endif
@@Ret:
	ret
DrawLevel endp

CheckPosition proc uses ebx esi edi x:DWORD,y:DWORD
	LOCAL nOut:DWORD
	LOCAL buffer:DWORD
	;-----------------------
	invoke GoToXY,hStdOut,x,y
	;-----------------------
	mov ebx,y
	shl ebx,16
	mov eax,x
	mov bx,ax
	;-----------------------
	invoke ReadConsoleOutputCharacter,hStdOut,addr buffer,1,ebx,addr nOut
	;-----------------------
	mov eax,dword ptr[buffer]
	;-----------------------
	ret
CheckPosition endp