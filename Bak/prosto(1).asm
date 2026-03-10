.data
	szOpenCommand	db "open music/1_monolit.wav type waveaudio alias Snd", 0
    szPlayCommand	db "play Snd notify", 0
    szPauseCommand	db "pause Snd", 0
    szResumeCommand	db "resume Snd", 0
    szCloseCommand	db "close Snd", 0

.code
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

Main proc 
	.while fCloseConsole == 0
		invoke mciSendString,addr szResumeCommand,0,0,0
		;------------------------
		.while fGameOver == 1
			;функции обновления и контроля событий
		.endw
		;------------------------
		invoke mciSendString,addr szPauseCommand,0,0,0
	.endw
	;--------------------
	ret
Main endp