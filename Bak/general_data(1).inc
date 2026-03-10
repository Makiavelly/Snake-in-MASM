MAX_STEP							= 10

.data
	bKey			db 30h ;'0'
	fGameOver		db 0
	fCloseConsole	db 0
	szPathSnd		db "music/hiphop.wav",0
	szMonFSnd		db "music/3_monolit.wav",0
	szMeSnd			db "music/itsme.wav",0
	szFailSnd		db "music/fail.wav",0
	
	szOpenCommand	db "open music/cycl.wav type waveaudio alias Snd", 0
    szPlayCommand	db "play Snd from 0", 0
    szPauseCommand	db "pause Snd", 0
    szResumeCommand	db "resume Snd", 0
    szResumeRepeat	db "resume Snd from 0", 0
    szCloseCommand	db "close Snd", 0
    szStatusCommand	db "status Snd mode",0
    szStoppedMsg	db "stopped",0

.data?
	hStdIn		dd ?
	hStdOut		dd ?
	hWind		dd ?
	buff		db 256 dup(?)
	
GameOverMenu	proto
CmpStr			proto :DWORD,:DWORD