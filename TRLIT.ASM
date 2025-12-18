;=================================================================
;	 Keyboard Int 09h/16h handler for TrLit project		 |
; This program is errorfree for compiling by A86 v4.02 assembler |
;=================================================================

MK:	jmp	Init	; Jump over data and resident code

; Data must be in code segment so it won't be thrown away with Install code.

True	EQU	0	; 00000000b
False	EQU	0FFh	; 11111111b

scan	DB	?	; Scancode. DO NOT change, insted of [‡] and [] keys
sngl	DB	?	; like var sngl: Boolean; in Pascal
c_lock	DB	?	; CL_Shift result

;;k	DB	?	; [MK]
;;kk	DB	?	; [MK+1]
;;ks	DB	?	; [MK+2]

;=================================================================
;	   Old 09h/16h interrupt vectors saves here.
;=================================================================
OldInt09	DD	?	; Address of original INT 09h
OldInt16	DD	?	; Address of original INT 16h

UpCase:
	cmp	al,61h
	jb	UpEx
	cmp	al,7Ah
	ja	UpEx
	and	al,11011111b
  UpEx: ret

Mode1:			; This rutine returns the value in AL register
	mov	ah,11h
	int	16h
	jz	@en1	; proverjaet na nalichie simvola v byfere
	cmp	al,0Dh	; propuskaet klavishu [Enter]
	je	@rt1
	cmp	al,20h	; nizhnjaja granica (#32)
	jb	@en1
	cmp	al,7Fh	; verhnjaja granica (#127)
	ja	@en1
  @rt1: mov	ah,12h
	int	16h
	test	ax,10h	; proverjaet statys [Scroll Lock] klavishi
	jz	@en1
	xor	al,al	; MOV AL,True =>> 0
	ret
  @en1:	mov	al,False
	ret

Mode2:			; This function returns the value into sngl variable
	mov	ah,11h
	int	16h
	jz	@ex2	; proverjaet na nalichie simvola v byfere
	mov	ah,12h
	int	16h
	test	ax,10h	; proverjaet (rev.) statys [Scroll Lock] klavishi
	jnz	@ex2
	mov	sngl,True
  @ex2: ret

;===============================================
;		Double keys
;===============================================
DKeys	DB	'SJZCY'		; 5 double keys
;-----------------------------------------------
Find:				; Returns the value into sngl variable
	push	bx
	lea	bx,DKeys+5	; na 1 bol'she tak-kak DEC BX v nachale
	call	UpCase
   F1E:	dec	bx
	cmp	al,[bx]		; poisk v DKeys
	jne	F2E
	mov	sngl,False
	pop	bx		; ravnosil'no JMP F3E no tak na 1 clock bistree
	ret			; i na 1 byte koroche
   F2E:	cmp	bx,OFFSET DKeys
	jne	F1E
	mov	sngl,True
   F3E:	pop	bx
	ret
;-----------------------------------------------

CL_Shift:		; This function returns the value into c_lock variable
	push	ax
	mov	ah,12h
	int	16h
	test	al,40h		; proverjaet [Caps Lock]
	jz	@er3
	mov	c_lock,True
	pop	ax		; esli sdelat' JMP @ex3 code bydet na 1 byte
	ret			; bol'she i na 1 clock dol'she
  @er3: mov	c_lock,False
  @ex3: pop	ax
	ret

;====================================================================
Convert2:
	mov	sngl,True	; sngl:=True
	call	ReadKey
	mov	[MK+2],al	; ks:=ReadKey
	call	UpCase		; AL:=UpCase(ks)
	xor	cl,cl		; like MOV CL,0 but it's faster

	cmp	al,'H'
	je	K1E
	cmp	al,'A'
	je	K2E
	cmp	al,'O'
	je	K3E
	cmp	al,'U'
	je	K4E
	jmp	K5E

   K1E:	mov	al,[MK]
	cmp	al,'s'
IF E	mov	cl,'Ë'
	cmp	al,'S'
IF E	mov	cl,'ò'
	cmp	al,'z'
IF E	mov	cl,'¶'
	cmp	al,'Z'
IF E	mov	cl,'Ü'
	cmp	al,'c'
IF E	mov	cl,'Á'
	cmp	al,'C'
IF E	mov	cl,'ó'
	jmp	K0E

   K2E:	mov	al,[MK]
	cmp	al,'j'
IF E	mov	cl,'Ô'
	cmp	al,'J'
IF E	mov	cl,'ü'
	cmp	al,'y'
IF E	mov	cl,'Ô'
	cmp	al,'Y'
IF E	mov	cl,'ü'
	jmp	K0E

   K3E:	mov	al,[MK]
	cmp	al,'y'
IF E	mov	cl,'Ò'
	cmp	al,'Y'
IF E	mov	cl,''
	cmp	al,'j'
IF E	mov	cl,'Ò'
	cmp	al,'J'
IF E	mov	cl,''
	cmp	cl,''
IF E	mov	scan,0
	jmp	K0E

   K4E:	mov	al,[MK]
	cmp	al,'y'
IF E	mov	cl,'Ó'
	cmp	al,'Y'
IF E	mov	cl,'û'
	cmp	al,'j'
IF E	mov	cl,'Ó'
	cmp	al,'J'
IF E	mov	cl,'û'

   K0E: cmp	cl,0
	jne	OutKey

   K5E: mov     sngl,False
	mov	al,[MK+2]
	mov	[MK],al		; k:=ks
	mov	cl,[MK+1]	; OutKey(kk)

OutKey:				; CL must contanes ASCII befor
	mov	ah,05h		; Insert Key into the buffer function
	mov	ch,scan		; Key scan code
	int	16h
	ret

ReadKey:			; Read Key from the buffer
	mov	ah,10h
	int	16h
	mov	scan,ah		; scancode saves in scan
	ret			; AL contanes ASCII

;=================================================================
;			Russian chars table
;=================================================================
E2RTab	DB	'†°Ê§•‰£',0,'®©™´¨≠ÆØÎ‡·‚„¢ÈÂ©ß'	; lower case chars

Convert1:
	mov	al,[MK]		; AL:=k
	call	Find		; Try to find double keys
	mov	al,[MK]		; vosstanavlivaet AL:=k

	cmp     al,'a'		; Nizhnjaja granica
	jb	C1E		; lower case
	cmp	al,'z'		; Verhnjaja granica
	ja	C1E

	cmp	al,'r'
IF E	mov	scan,0		; scan:=0 if [r] pressed
	sub	al,'a'		; 61h,62h... =>> 00,01,...
	call	C0E
	jmp	C3E

   C0E:	lea	bx,E2RTab
	xlat
	ret
	
   C1E: cmp	al,'A'		; Nizhnjaja granica
	jb	C2E		; Upper case chars
	cmp	al,'Z'		; Verhnjaja granica
	ja	C2E
	sub	al,'A'		; 80h,81h... =>> 00,01,...
	call	C0E
	cmp	al,'Ø'
IF BE	sub	al,20h		; Upper case converting
	cmp	al,'Ø'
IF A	sub	al,50h		; ----||----
	jmp	C3E

   C2E:	cmp	al,'\'
IF E	mov	al,'Ì'
	cmp	al,''''
IF E	mov	al,'Ï'
	cmp	al,'`'
IF E	mov	al,'Í'
	cmp	al,'|'
IF E	mov	al,'ù'
	cmp	al,'_'
IF E	mov	al,'ú'
	cmp	al,'~'
IF E	mov	al,'ö'
	cmp	al,80h
	jb	C3E

	call	CL_Shift
	cmp	c_lock,True
	jne	C3E
	cmp	al,0AFh		; tochka razriva
IF A	sub	al,50h
IF B	add	al,50h

   C3E:	cmp	al,0
	je	C4E
	mov	cl,al
	mov	[MK+1],cl
	cmp	sngl,True
	jne	C4E
	call	OutKey		; if (sngl) and (al<>#0) then OutKey

   C4E:				; INT 09h ends here !!
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	iret

;=======================================================================
NewInt09:
	push	ds		; saves preinterrupt DATE segment
	push	ax		;
	push	bx		; DO NOT any other registeres within INT 09h
	push	cx		;

	pushf			; DO NOT popf this one
	call	far cs:OldInt09	; Old INT 09h calling at first

	push	cs		;
	pop	ds		; DATE segment := CODE segment

	call	Mode2		; Returns the value into sngl variable

	call	Mode1
	cmp	al,True
	jne	C4E		; To end of INT 09h
	cmp	sngl,True
	je	@then

	call	Convert2
	cmp	sngl,True
	je	C4E		; To end of INT 09h
	jmp	Convert1	; if not sngl then Convert1

 @then:	call	ReadKey		; Reads the key from the buffer
	mov	[MK],al		; like k:=ReadKey
	jmp	Convert1	; Converts them and wrote into the buffer
				; INT 09h ends within Convert1 !!
;------------------------------------------------------------------------

;------------------------------------------------------------------------
NewInt16:
	cmp	ax,'Tr'
	jne	@norm
	cmp	bx,'Lt'
	jne	@norm
	cmp	cx,0		; Installation check function
	jne	@one
	mov	ax,00CCh	; Installed version
	mov	dx,1234h	; Installation presents condition
	mov	cx,cs		; Code segment location (v1.99.1)
	iret
  @one: cmp     cx,1            ; Old INT 09h vector function
	jne	@two
	les	bx,cs:WORD PTR OldInt09	; ES:BX =>> Old INT 09h vector return
	iret
  @two: cmp	cx,2		; Old INT 16h vector function
	jne	@norm
	les	bx,cs:WORD PTR OldInt16	; ES:BX =>> Old INT 16H vector return
	iret
 @norm:	jmp	far	cs:OldInt16
;---------------------------------------------------------------------------

;==============================================================
; All data and code beyond this line will not been resident !!
;==============================================================
Init:
	mov	bx,0081h	; parameters string begining offset
	call	@Scan
	cmp	al,0D
IF E	jmp	Detect
	cmp	al,'/'
IF NE	jmp	@AErr
	inc	bl
	call	@Scan
	cmp	al,'?'
IF E	jmp	@Help
	cmp	al,'H'
IF E	jmp	@Help
	cmp	al,'U'
	je	A2E
	cmp	al,'Q'
IF NE	jmp	@AErr
	call	@Betah
	mov	[MK+3],al	; vse chto ne 0 - False ;))
	jmp	Detect

   A2E:	inc	bl
	call	@Scan
	cmp	al,'Q'
IF E	jmp	@PrmUQ
	dec	bl		; @Betah will INC it later ;))
	jmp	@PrmU

@Scan:
	mov	al,[bx]
	call	UpCase
	cmp	al,20h
	jne	S1E
	inc	bl
	cmp	bl,[0080h]
	jne	@Scan
  S1E:	ret

@Betah:
	inc	bl
	call	@Scan
	cmp	al,0Dh
IF E	ret
	pop	ax
	pop	ax
	jmp	@AErr

@PrmUQ:
	call	@Betah
	mov	[MK+3],al	; vse chto ne 0 - False ;))
	jmp	@PU1

@PrmU:
	call	@Betah

  @PU1:	xor	cx,cx
	call	TrAPI
	push	cx		; Code segment of installed TSR TrLit
	cmp	dx,1234h
	jne	@UErr1

	mov	ax,3509h
	int	21h
	mov	dx,es
	cmp	cx,dx
	jne	@UErr2
	mov	ax,3516h
	int	21h
	mov	dx,es
	cmp	cx,dx
	jne	@UErr2

	push	ds
	mov	cx,01
	call	TrAPI
	mov	dx,bx
	mov	ds,es
	mov     ax,2509h	; Set INT 09h old vector
	int     21h
	mov	cx,02
	call	TrAPI
	mov	dx,bx
	mov	ds,es
	mov	ax,2516h	; Set INT 16h old vector
	int	21h
	pop	ds		; vosstanavlivaet samij gluchnij register :(

	pop	es
	mov	ah,49h
	int	21h

	mov     cx,0028h
	lea     dx,USucc
	call    @Disp
	xor     al,al		; ERRORLEVEL=00 ( All right )
	jmp     Terminate

@UErr1:
	mov	cx,0016h
	lea	dx,UErr1
	call	@Disp
	mov	al,02		; ERRORLEVEL=02 ( TrLit not detected )
	jmp	Terminate

@UErr2:
	mov	cx,0031h
	lea	dx,UErr2
	call	@Disp
	mov	al,03		; ERRORLEVE=03 ( INT 09h/16h hooked after me )
	jmp	Terminate

;===========================================
;		Help screen
;===========================================
@Help:
	call	@Betah
	mov	cx,00F4h
	lea	dx,Help
	call	@Disp
        xor     al,al           ; ERRORLEVEL=00	( All right )
        jmp     Terminate       ; not installed help request

;==========================================
;	  Wrong arguments message
;==========================================
@AErr:
	mov	cx,0026h
	lea	dx,AErr
	call	@Disp
        mov     al,04           ; ERRORLEVEL=04 ( Wrong argument(s) )
        jmp     Terminate       ; not istalled wrong arguments detected

Detect:
	xor	cx,cx		; like MOV CX,0 but faster
	call	TrAPI
	cmp	dx,1234h	; TrLit installed?
	jne	Install		; No, let's do it
	jmp	IError		; Yes, installation error

TrAPI:
	mov	ax,'Tr'
	mov	bx,'Lt'
	int	16h
	ret

Install:
	;===============================================
	;		INT 09h hooking
	;===============================================
	mov	ax,3509h	; Request function 35h
	int     21h		; Get vector for kbd (interrupt 09h)
	mov     WORD PTR OldInt09,bx	; Store address of original
	mov     WORD PTR OldInt09+2,es	;   keyboard interrupt
	lea     dx,NewInt09	; DS:DX points to new INT 09h handler
	mov     ax,2509h	; Request function 25h
	int     21h		; Set vector with address of NewHandler

	;==============================================
	;		INT 16h hooking
	;==============================================
	mov	ax,3516h	; Request function 35h
	int     21h		; Get vector for kbd (interrupt 16h)
	mov     WORD PTR OldInt16,bx	; Store address of original
	mov     WORD PTR OldInt16+2,es	;  keyboard interrupt
	lea     dx,NewInt16	; DS:DX points to new INT 16h handler
	mov     ax,2516h	; Request function 25h
	int     21h		; Set vector with address of NewHandler

	call	ISuccess	; Installation success message

	;==============================================
	;	Free environment location of memory
	;==============================================
	mov	ax,[002Ch]	; Env. segment from the PSP
	cmp	ax,0		; proverka na vshivost' ;))
	je	@Cont		; esli Env. net, to i osvobozhdat' nechego
	mov	es,ax		;   no kazhetsja oni est' ;))
	mov	ah,49h		; Free memory function
	int	21h		; is working ;))
@Cont:
	;==============================================
	;	Terminate but stay resident
	;==============================================
	lea     dx,Init		; DX = bytes in resident section
	mov	cl,4		; Calculates resident blok size
	shr	dx,cl		;	in paragrafs
	inc	dx		;  1 paragraf = 16 bytes
	mov	ax,3100h	; Terminate but Stay Resident
	int	21h		;   by DOS 31h function

ISuccess:			; Displaes successfull installetion message
	mov	cx,0092h	; ISucMes length number
	lea	dx,ISucMes
	call	@Disp
	ret

;==================================================
; Converts Binary to Deximary of version expration
;==================================================
Bin2Dex:			; AX dolzhen soderzhat' delimoe pered vhodom
	lea	si,IErrMes+24	; Address for Dex output
	mov	[MK],si
	add	si,2
	mov	cx,000Ah	; Delitel'
   C20:	cmp	ax,000Ah	; Znachenie < 10 ??
	jb	C30		;   Yes, exit
	xor	dx,dx		; ochistit' chast' chastnogo
	div	cx		; Divide to 10
	or	dl,'0'		; Converts Dex to ASCII
	mov	[si],dl		; Zapisat' ASCII
	dec	si
	cmp	si,[MK]
	jne	C20
	dec	si		; propyskaet tochky
	jmp	C20
   C30: or	al,'0'		; Zapisat' poslednee chastnoe
	mov	[si],al
	ret

@Disp:
	cmp	byte[MK+3],True
	jne	D1E
	mov	ah,40h
	mov	bx,01
	int	21h
  D1E:	ret

IError:				; Displaes error message and terminates
	call	Bin2Dex
	mov	cx,003Fh	; IErrMes length
	lea	dx,IErrMes
	call	@Disp
	mov	al,01		; ERRORLEVEL=01 ( Some TrLit version
				;   alredy installed )
Terminate:
	mov	ah,4Ch	; Terminates installation with ERRORLEVEL=AL
	int	21h

;=======================================
;    Date used by init module only
;=======================================
;;PDVer	DW	?	; [MK]
;;Disp	DB	?	; [MK+3] =>> Boolean display mode flag

Help:
	DB	'Using of TrLit driver is very homely:',0D,0A
	DB	'TRLIT[.COM] [/<option>]',0D,0A
	DB	'˛ /?   This help screen',0D,0A
	DB	'˛ /H   This help screen',0D,0A
	DB	'˛ /Q   Quiet executing',0D,0A
	DB	'˛ /U   Uninstall the driver',0D,0A
	DB	'˛ /UQ  Quiet uninstall',0D,0A
	DB	'Upper and low case of the chars are identical.',0D,0A

ISucMes:
	DB	'TrLit version 2.04 freeware installed successful',0D,0A
	DB	'For switch between languages use [Scroll Lock] key',0D,0A
	DB	'Copyright by Rostislav Krasny, Israel 1998',0D,0A

IErrMes	DB	'Resident TrLit version 0.00 detected, installation canceled.',0D,0A,07
AErr	DB	'Wrong argument, program terminated.',0D,0A,07
UErr1	DB	'TrLit not detected.',0D,0A,07
UErr2	DB	'INT 09h/16h hooked after me, cannot uninstall.',0D,0A,07
USucc	DB	'TrLit has been uninstalled successful.',0D,0A
