include main.inc

.code
start:
	invoke 
	invoke main
	
	inkey
	
	invoke ExitProcess,eax
end start