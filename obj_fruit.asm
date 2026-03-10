CreateFruit		proto
DrawFruit		proto

FRUIT struct
	x			DWORD	?
	y			DWORD	?
	sprite		DWORD	?
	reserv		DWORD	?
FRUIT ends

TIME_BLINK		equ		10

.data
	szFruitFt	db		1h,0h
	szFruitSd	db		2h,0h

.data?
	fruit		FRUIT	<>
	blink		dd		?
	
.code
CreateFruit proc uses ebx esi edi
	LOCAL x:DWORD
	LOCAL y:DWORD
	;----------------------
@@Do:
	invoke RangedRand,2,80
	mov x,eax
	;----------------------
	invoke RangedRand,2,33
	mov y,eax
	;----------------------
	invoke CheckCursorPosition,hStdOut,x,y
	;----------------------
	cmp al,20h
	je @F
	jmp @@Do
	;----------------------
@@:
	mov eax,x
	mov fruit.x,eax
	mov	eax,y
	mov fruit.y,eax
	;----------------------
	lea eax,szFruitFt
	mov fruit.sprite,eax
	mov blink,0
	;----------------------
	ret
CreateFruit endp

DrawFruit proc uses ebx esi edi
	
	inc blink
	;----------------------
	.if blink >= TIME_BLINK
		lea eax,szFruitFt
		.if fruit.sprite == eax
			lea eax,szFruitSd
			mov fruit.sprite,eax
		.else 
			mov fruit.sprite,eax
		.endif
		;---------------------
		mov blink,0
	.endif
	
	invoke GoToXY,hStdOut,fruit.x,fruit.y
	;----------------------
	invoke SetConsoleTextAttribute,hStdOut,cLightRed
	;----------------------
	mov eax,fruit.sprite
	invoke PrintStr,eax
	;----------------------
	ret
DrawFruit endp