include congame.inc
includelib congame.lib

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
;==========================================
CmpStr			proto :DWORD,:DWORD

.const
	MAX_WIDTH		equ 82
	MAX_HEIGHT		equ 42

.data?
	szErrorBuffer	db	256	dup (?)

.data
	nameTitle		db "Snake Game",0 
