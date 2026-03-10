include main.inc

.code
start:
	invoke main
	
	inkey
	
	invoke ExitProcess,eax
end start