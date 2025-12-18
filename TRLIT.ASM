;=================================================================
;	 Keyboard Int 09h/16h handler for TrLit project		 |
; This program is errorfree for compiling by A86 v4.02 assembler |
;=================================================================

MMK:	jmp	Init	; Jump to initializing module

; Data must be in code segment so it won't be thrown away with Install code.
; Normaly JMP Init takes 3 bytes, so let's use it for our needs ;))

True	EQU	0	; 00000000b
False	EQU	0FFh	; 11111111b
MK	EQU	0A4h	; DTA & formated par. reverce location within PSP block

scan	DB	?	; Scancode. DO NOT change, insted of [à] and [ð] keys
sngl	DB	?	; like var sngl: Boolean; in Pascal

;;c_lock	DB	?	; [100h-MK+2] => [Caps Lock] status in Convert1
;;k		DB	?	; [100h-MK]
;;kk		DB	?	; [100h-MK+1]

UpCase:
	cmp	al,'a'
	jb	U1E
	cmp	al,'z'
	ja	U1E
	and	al,11011111b
   U1E:	ret

;====================================================================
Convert2:
	call	ReadKey
	mov	ah,al		; AH:=ReadKey
	call	UpCase		; AL:=UpCase(ReadKey)
	xor	cl,cl		; esli 0 =>> priznak NOT sngl
	mov	[sngl-MK],cl	; sngl:=True
	mov	bl,al
	mov	al,[100h-MK]

	cmp	bl,'H'
	je	K1E
	cmp	bl,'A'
	je	K2E
	cmp	bl,'O'
	je	K3E
	cmp	bl,'U'
	je	K4E
	jmp	K5E

   K1E:	cmp	al,'s'
IF E	mov	cl,'è'
	cmp	al,'S'
IF E	mov	cl,'˜'
	cmp	al,'z'
IF E	mov	cl,'¦'
	cmp	al,'Z'
IF E	mov	cl,'†'
	cmp	al,'c'
IF E	mov	cl,'ç'
	cmp	al,'C'
	jne	K0E
	mov	cl,'—'
	jmp	short	K0E

   K2E:	cmp	al,'j'
IF E	mov	cl,'ï'
	cmp	al,'J'
IF E	mov	cl,'Ÿ'
	cmp	al,'y'
IF E	mov	cl,'ï'
	cmp	al,'Y'
	jne	K0E
	mov	cl,'Ÿ'
	jmp	short	K0E

   K3E:	cmp	al,'y'
IF E	mov	cl,'ñ'
	cmp	al,'Y'
IF E	mov	cl,'ð'
	cmp	al,'j'
IF E	mov	cl,'ñ'
	cmp	al,'J'
IF E	mov	cl,'ð'
	cmp	cl,'ð'
	jne	K0E
	mov	[scan-MK],0
	jmp	short	K0E

   K4E:	cmp	al,'y'
IF E	mov	cl,'î'
	cmp	al,'Y'
IF E	mov	cl,'ž'
	cmp	al,'j'
IF E	mov	cl,'î'
	cmp	al,'J'
	jne	K0E
	mov	cl,'ž'

   K0E: cmp	cl,0
	jne	OutKey

   K5E: mov	[sngl-MK],False
	mov	[100h-MK],ah	; k:=ReadKey
	mov	cl,[100h-MK+1]	; OutKey(kk)

OutKey:				; CL must contanes ASCII befor
	mov	ah,05h		; Insert Key into the buffer function
	mov	ch,[scan-MK]	; Key scan code
	int	16h
	ret

ReadKey:			; Read Key from the buffer
	mov	ah,10h
	int	16h
	mov	[scan-MK],ah	; scancode saves in scan
	ret			; AL contanes ASCII

;=================================================================
;		Russian chars table and double keys
;=================================================================
E2RTab	DB	' ¡æ¤¥ä£',0,'¨©ª«¬­®¯ëàáâã¢éå©§'	; lower case chars
DKeys	DB	'SJCYZ'					; 5 double keys

Convert1:
	mov	al,[100h-MK]	; AL:=k
	call	UpCase
	lea	bx,DKeys-MK
   F1E:	cmp	al,[bx]		; poisk v DKeys
	jne	F2E
	mov	[sngl-MK],al	; vse chto ne 0 =>> False
	jmp	short	F3E
   F2E:	inc	bx		; sledyuschij element
	cmp	bx,OFFSET DKeys+5-MK	; vishli za granicy ili net?
	jne	F1E
	mov	[sngl-MK],True
   F3E:	mov	al,[100h-MK]	; vosstanavlivaet AL:=k

	cmp     al,'a'		; Nizhnjaja granica
	jb	C1E		; lower case
	cmp	al,'z'		; Verhnjaja granica
	ja	C1E

	cmp	al,'r'
IF E	mov	[scan-MK],0	; scan:=0 if [r] pressed
	sub	al,'a'		; 61h,62h... =>> 00,01,...
	call	C0E
	jmp	short	C3E

   C0E:	lea	bx,E2RTab-MK
	xlat
	ret
	
   C1E: cmp	al,'A'		; Nizhnjaja granica
	jb	C2E		; Upper case chars
	cmp	al,'Z'		; Verhnjaja granica
	ja	C2E
	sub	al,'A'		; 80h,81h... =>> 00,01,...
	call	C0E
	cmp	al,0B0h
	jb	CSE
	sub	al,30h		; Upper case converting
   CSE:	sub	al,20h		; ----||----
	jmp	short	C3E

   C2E:	cmp	al,'\'
IF E	mov	al,'í'
	cmp	al,''''
IF E	mov	al,'ì'
	cmp	al,'`'
IF E	mov	al,'ê'
	cmp	al,'|'
IF E	mov	al,''
	cmp	al,'_'
IF E	mov	al,'œ'
	cmp	al,'~'
IF E	mov	al,'š'
	cmp	al,80h
	jb	C3E

	cmp	byte [100h-MK+2],True	; Vse chto ne 0 =>> False ;))
	je	C3E
	cmp	al,0AFh		; tochka razriva
	ja	CCE
	add	al,0A0h		; logichno, isn't it? ;))
   CCE:	sub	al,050h

   C3E:	cmp	al,0
	je	C4E
	mov	cl,al
	mov	[100h-MK+1],cl
	cmp	[sngl-MK],True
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
	push	bx		; DO NOT use any other registers
	push	cx		;	within INT 09h !!

	pushf			; DO NOT popf this one
	call	far cs:[OldInt09-MK]	; Old INT 09h calling at first

	push	cs		;
	pop	ds		; DATE segment := CODE segment

	mov	ah,11h
	int	16h
	jz	C4E		; proverjaet na nalichie simvola v byffere
	cmp	al,0Dh		; propuskaet klavishu [Enter]
	je	@md1

	cmp	ah,51h		; Gluchnopoperechnie klavishi ;))
	ja	@md2
	cmp	ah,4Ah		;
	je	@md2		; Mozhno proverjat' po chetnosti,
	cmp	ah,4Ch		; no effektivnost' i optimizacija
	je	@md2		; tezhe :(
	cmp	ah,4Eh		;
	je	@md2		;
  @md3:	cmp	ah,46h
	ja	@en1

  @md2:	cmp	al,08
	jne	@md0
	cmp	[sngl-MK],True
	je	@md0
	call	ReadKey
  @en1:	mov	[sngl-MK],True
	jmp	short	C4E

  @md0:	cmp	al,20h		; nizhnjaja granica (#32)
	jb	C4E
	cmp	al,7Fh		; verhnjaja granica (#127)
	ja	C4E
  @md1: mov	ah,12h
	int	16h
	test	al,10h		; proverjaet statys [Scroll Lock] klavishi
	jz	@en1
	and	al,40h		; proverjaet statys [Caps Lock] klavishi
	mov	[100h-MK+2],al
	
	cmp	[sngl-MK],True
	je	@then

	call	Convert2
	cmp	[sngl-MK],True
	je	C4E		; To end of INT 09h
	jmp	Convert1	; If not sngl then Convert1 and goto the
				;	end of INT 09h

 @then:	call	ReadKey		; Reads the key from the buffer
	mov	[100h-MK],al	; like k:=ReadKey
	jmp	Convert1	; Converts them and wrote into the buffer
				; INT 09h ends within Convert1 !!

;=================================================================
;	   Old 09h/16h interrupt vectors saves here.
;=================================================================
OldInt09	DD	?	; Address of original INT 09h
OldInt16	DD	?	; Address of original INT 16h
;=================================================================
NewInt16:			; NOT fully comateable for versions befor 2.30
	cmp	ax,'Tr'
	jne	@norm
	cmp	bx,'Lt'
	jne	@norm
	cmp	cl,0		; Installation check function
	jne	@one
	mov	ax,00E6h	; Installed version
	mov	dx,1234h	; Installation presents condition
	mov	cx,cs		; Code segment location (v1.99.1)
	iret
  @one: cmp     cl,1            ; Old INT 09h vector function
	jne	@two
	les	bx,cs:WORD PTR OldInt09-MK	; ES:BX =>> Old INT 09h vector
	iret
  @two: cmp	cl,2		; Old INT 16h vector function
	jne	@norm
	les	bx,cs:WORD PTR OldInt16-MK	; ES:BX =>> Old INT 16H vector
	iret
 @norm:	jmp	far cs:[OldInt16-MK]
;==============================================================

;==============================================================
; All data and code beyond this line will not been resident !!
;==============================================================
Granica:		; tochka razriva TSR i vsego ostal'nogo

@Scan:
	mov	al,[bx]
	call	UpCase
	cmp	al,20h
	jne	S1E
	inc	bl
	cmp	bl,[0080h]
	jne	@Scan
   S1E:	ret

@Betah:			; DO NOT separite this one with @AErr by anything !!
	inc	bl
	call	@Scan
	cmp	al,0Dh
IF E	ret

@AErr:
	mov	cx,0026h
	lea	dx,AErr
	call	@Disp
	mov	al,04		; ERRORLEVEL=04 ( Wrong argument(s) )
	jmp	short	@Term	; not istalled wrong arguments detected

@PrmUQ:
	call	@Betah
	mov	[MMK+3],al	; vse chto ne 0 - False ;))
	jmp	short	@PU1

Init:
	mov	bx,0081h	; parameters string begining offset
	call	@Scan
        cmp     al,0D
        je      DDT		; JMP SHORT Detect =>> dalekovato bydet :(
	cmp	al,'/'
	jne	@AErr
	inc	bl
	call	@Scan
	cmp	al,'?'
	je	@Help
	cmp	al,'H'
	je	@Help
	cmp	al,'U'
	je	A2E
	cmp	al,'Q'
	jne	@AErr
	call	@Betah
	mov	[MMK+3],al	; vse chto ne 0 - False ;))
   DDT:	jmp	short	Detect

;===========================================
;		Help screen
;===========================================
@Help:
	call	@Betah
	mov	cx,00F4h
	lea	dx,Help
	call	@Disp
	xor	al,al			; ERRORLEVEL=00	( All right )
 @Term:	jmp	short	Terminate	; not installed help request

   A2E:			; Obrivok ot Init module
	inc	bl
	call	@Scan
	cmp	al,'Q'
	je	@PrmUQ
	dec	bl		; @Betah will INC it later ;))

@PrmU:
	call	@Betah

  @PU1:	xor	cl,cl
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
	mov	cl,01
	call	TrAPI
	mov	dx,bx
	mov	ds,es
	mov     ax,2509h	; Set INT 09h old vector
	int     21h
	mov	cl,02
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
	jmp	short     Terminate

Detect:
	xor	cl,cl		; like MOV CL,0 but faster
	call	TrAPI
	cmp	dx,1234h	; TrLit installed?
	jne	Install		; No, let's do it
	call	Bin2Dex		; Yes, installation error
	mov	cx,003Fh	; IErrMes length
	lea	dx,IErrMes
	call	@Disp
	mov	al,01		; ERRORLEVEL=01 ( Some TrLit version
				;   alredy installed )
Terminate:
	mov	ah,4Ch		; Terminates installation with ERRORLEVEL=AL
	int	21h

@UErr1:
	mov	cx,0016h
	lea	dx,UErr1
	call	@Disp
	mov	al,02		; ERRORLEVEL=02 ( TrLit not detected )
	jmp	short	Terminate

@UErr2:
	mov	cx,0031h
	lea	dx,UErr2
	call	@Disp
	mov	al,03		; ERRORLEVE=03 ( INT 09h/16h hooked after me )
	jmp	short	Terminate

TrAPI:
	mov	ax,'Tr'
	mov	bx,'Lt'
	int	16h
	ret

Install:
	;==============================================
	;  Displaes successful installation message
	;==============================================
	mov	cx,0095h	; ISucMes length number
	lea	dx,ISucMes
	call	@Disp

	;====================================================
	;	Moves TSR module begining from cs:005Ch
	; DO NOT use any input/output functions after this!!
	;====================================================
	mov	bx,0100h
   M1E:	mov	ax,[bx]
	mov	[bx-MK],ax
	inc	bx
	cmp	bx,Granica	; DO NOT -MK here !!!
	jb	M1E

	;===============================================
	;		INT 09h hooking
	;===============================================
	mov	ax,3509h	; Request function 35h
	int     21h		; Get vector for kbd (interrupt 09h)
	mov     WORD PTR OldInt09-MK,bx		; Store address of original
	mov     WORD PTR OldInt09+2-MK,es	;   keyboard interrupt
	lea     dx,NewInt09-MK	; DS:DX points to new INT 09h handler
	mov     ax,2509h	; Request function 25h
	int     21h		; Set vector with address of NewHandler

	;==============================================
	;		INT 16h hooking
	;==============================================
	mov	ax,3516h	; Request function 35h
	int     21h		; Get vector for kbd (interrupt 16h)
	mov     WORD PTR OldInt16-MK,bx		; Store address of original
	mov     WORD PTR OldInt16+2-MK,es	;  keyboard interrupt
	lea     dx,NewInt16-MK	; DS:DX points to new INT 16h handler
	mov     ax,2516h	; Request function 25h
	int     21h		; Set vector with address of NewHandler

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
X1 EQU ((Granica-1-MK) mod 16)		; delitsja ili ne delitsja?
#IF X1
	lea     dx,((Granica-1-MK)/16)+1	; DX = paragraphs of TSR block
#ELSE
	lea	dx,((Granica-1-MK)/16)		; DX = paragraphs of TSR block
#ENDIF
	mov	ax,3100h	; Terminate but Stay Resident
	int	21h		;   by DOS 31h function

;==================================================
; Converts Binary to Deximary of version expration
;==================================================
Bin2Dex:			; AX dolzhen soderzhat' delimoe pered vhodom
	lea	bx,IErrMes+24	; Address for Dex output
	mov	[MMK],bx
	add	bx,2
	mov	cx,000Ah	; Delitel'
   C20:	cmp	ax,000Ah	; Znachenie < 10 ??
	jb	C30		;   Yes, exit
	xor	dx,dx		; ochistit' chast' chastnogo
	div	cx		; Divide to 10
	or	dl,'0'		; Converts Dex to ASCII
	mov	[bx],dl		; Zapisat' ASCII
	dec	bx
	cmp	bx,[MMK]
	jne	C20
	dec	bx		; propyskaet tochky
	jmp	short	C20
   C30: or	al,'0'		; Zapisat' poslednee chastnoe
	mov	[bx],al
	ret

@Disp:
	cmp	byte [MMK+3],True
	jne	D1E
	mov	ah,40h
	mov	bx,01
	int	21h
  D1E:	ret

;============================================================
;  Date used by init module only... from now not so only ;))
;============================================================
;;PDVer	DW	?	; [MMK]
;;Disp	DB	?	; [MMK+3] =>> Boolean display mode flag

Help:
	DB	'Using of TrLit driver is very homely:',0D,0A
	DB	'TRLIT[.COM] [/<option>]',0D,0A
	DB	'þ /?   This help screen',0D,0A
	DB	'þ /H   This help screen',0D,0A
	DB	'þ /Q   Quiet executing',0D,0A
	DB	'þ /U   Uninstall the driver',0D,0A
	DB	'þ /UQ  Quiet uninstall',0D,0A
	DB	'Upper and low case of the chars are identical.',0D,0A

ISucMes:
	DB	'TrLit version 2.30 freeware installed successful.',0D,0A
	DB	'For switch between languages use [Scroll Lock] key.',0D,0A
	DB	'Copyright by Rostislav Krasny, Israel 1998.',0D,0A

IErrMes	DB	'Resident TrLit version 0.00 detected, installation canceled.',0D,0A,07
AErr	DB	'Wrong argument, program terminated.',0D,0A,07
UErr1	DB	'TrLit not detected.',0D,0A,07
UErr2	DB	'INT 09h/16h hooked after me, cannot uninstall.',0D,0A,07
USucc	DB	'TrLit has been uninstalled successful.',0D,0A
