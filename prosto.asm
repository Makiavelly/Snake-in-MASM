.data
	szOpenCommand	db "open music/cycl.wav type waveaudio alias Snd", 0
    szPlayCommand	db "play Snd notify", 0
    szPauseCommand	db "pause Snd", 0
    szResumeCommand	db "resume Snd", 0
    szResumeRepeat	db "resume Snd from 0", 0
    szCloseCommand	db "close Snd", 0
    szStatusCommand	db "status Snd mode",0
    szStoppedMsg	db "stopped",0

.data?
	buff			db 256 dup(?)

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
			invoke mciSendString,addr szStatusCommand,addr buff,256,0
			invoke CmpStr,addr buff,addr szStoppedMsg
			.if eax == 1
				invoke mciSendString,addr szPlayCommand,0,0,0
			.endif
		.endw
		;------------------------
		invoke mciSendString,addr szPauseCommand,0,0,0
	.endw
	;--------------------
	ret
Main endp