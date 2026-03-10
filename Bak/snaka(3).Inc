include congame.inc
includelib congame.lib
comment~.686P
.model flat, stdcall
option casemap:none

include WINDOWS.INC
include wincsv32.inc
include kernel32.inc
include user32.inc
include winmm.inc
include MSVCRT.INC
includelib msvcrt.lib
includelib wincsv32.lib
includelib kernel32.lib
includelib user32.lib
includelib winmm.lib~

include minifmod\mfmplayer.inc
includelib minifmod\mfmplayer.lib
include general_data.inc
include macro.inc
include obj_fruit.asm
include obj_snake.asm
include engine.asm
include interface.asm

;==========================================

Main			proto
;SetWindowSize	proto :DWORD,:DWORD,:DWORD
;HideCursor		proto :DWORD
;GetConsoleWindow proto

;==========================================

.const
	MAX_WIDTH		equ 82
	MAX_HEIGHT		equ 42

.data?
	szErrorBuffer	db	256	dup (?)

.data
	nameTitle		db "Snake Game",0 
