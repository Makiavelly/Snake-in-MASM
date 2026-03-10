comment~ ===========================================================
                         Console Game Library
====================================================================~

.686P
.mmx
.xmm
.model flat, stdcall
option casemap:none

;-----------------------------------------------------------
;                        Libraries
;-----------------------------------------------------------

include WINDOWS.INC
include wincsv32.inc
include kernel32.inc
include user32.inc
include winmm.inc
include fpu.inc
includelib wincsv32.lib
includelib kernel32.lib
includelib user32.lib
includelib winmm.lib

;-----------------------------------------------------------
;                        Prototypes
;-----------------------------------------------------------

PrintStr				proto :DWORD
StrLen					proto :DWORD
GoToXY					proto :DWORD,:DWORD,:DWORD
OutputNum				proto :DWORD,:DWORD,:DWORD,:DWORD
RangedRand				proto :WORD,:WORD
CheckCursorPosition		proto :DWORD,:DWORD,:DWORD
SetConsoleWindowSize	proto :DWORD,:DWORD,:DWORD
HideConsoleCursor		proto :DWORD
GetConsoleWindow		proto
CleanConsole			proto :DWORD

;-----------------------------------------------------------
;                       Structurs
;-----------------------------------------------------------

EVENT union
	KeyEvent				KEY_EVENT_RECORD <>
	MouseEvent				MOUSE_EVENT_RECORD <>
	WindowBufferSizeEvent	WINDOW_BUFFER_SIZE_RECORD <>
	MenuEvent				MENU_EVENT_RECORD <>
	FocusEvent				FOCUS_EVENT_RECORD <>
EVENT ends

INPUT_RECORD struct
	EventType			dw ?
	AlignmentPadding	dw ?
	Event				KEY_EVENT_RECORD <>
INPUT_RECORD ends

;-----------------------------------------------------------
;                          Data
;-----------------------------------------------------------

cBlack								= 0
cBrown 								= 6
cLightGreen							= 10
cLightRed							= 12
cLightCyan							= 11
cYellow								= 14
cWhite								= 15
cPanel								= 48
sizeCommand							= 7
ENABLE_VIRTUAL_TERMINAL_PROCESSING	= 4h
ENABLE_PROCESSED_OUTPUT				= 1h
ENABLE_VIRTUAL_TERMINAL_INPUT		= 200h
	
.data
	szCommand	db 27,"[2J",0 ;код очистки экрана консоли