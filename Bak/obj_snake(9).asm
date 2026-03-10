DrawSnake		proto	:DWORD,:DWORD,:DWORD
DrawTail		proto
ClearTail		proto
CreateSnake		proto

SNAKE struct
	x			DWORD	?
	y			DWORD	?
	direction	BYTE	?
	            BYTE	?
	speed		DWORD	?
SNAKE ends

TAIL struct
	x			DWORD	?
	y			DWORD	?
TAIL ends

.const
	MAX_SPEED	equ		10
	MAX_TAIL	equ		500	

.data?
	snake		SNAKE	<>
	speedCount	dd		? ;для выжидания отрисовки движения (относительно работы процессора)
	nTail		dd		?
	
.data
	tail		TAIL	MAX_TAIL	dup(<0,0>)
	szHead		db		"O",0
	szTail		db		"o",0
	
.code
DrawSnake proc uses ebx esi edi hOut:DWORD,x:DWORD,y:DWORD
	
	invoke goToXY,hOut,x,y
	;-----------------------
	invoke SetConsoleTextAttribute,hOut,cLightCyan
	;-----------------------
	invoke printStr,addr szHead
	;-----------------------
	ret
DrawSnake endp

ClearTail proc uses ebx esi edi
	
	lea esi,tail
	;------------------------
	xor ecx,ecx
@@For:
	cmp ecx,nTail
	jge @@Ret
	;------------------------
	mov dword ptr[esi],0
	mov dword ptr[esi+4],0
	;------------------------
	add esi,sizeof TAIL
	inc ecx
	jmp @@For
	;------------------------
@@Ret:
	ret
ClearTail endp

CreateSnake proc uses ebx esi edi
	
	mov snake.x,40
	mov snake.y,20
	mov snake.direction,31h
	mov snake.speed,MAX_SPEED
	mov speedCount,0
	;------------------------
	invoke ClearTail
	;------------------------
	mov nTail,0
	;------------------------
	ret
CreateSnake endp

DrawTail proc uses ebx esi edi
	
	invoke SetConsoleTextAttribute,hStdOut,cLightCyan
	;------------------------
	lea esi,tail
	;------------------------
	xor ecx,ecx
@@For:
	cmp ecx,nTail
	jge @@Ret
	;------------------------
	mov eax,dword ptr[esi]
	mov ebx,dword ptr[esi+4]
	;------------------------
	.if eax == 0 || ebx == 0
		jmp @@Ret
	.endif
	;------------------------
	invoke goToXY,hStdOut,eax,ebx
	invoke printStr,addr szTail
	;------------------------
	add esi,sizeof TAIL
	inc ecx 
	jmp @@For
	;------------------------
@@Ret:
	ret
DrawTail endp