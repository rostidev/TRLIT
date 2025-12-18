;=================================================================
;	 Keyboard Int 09h/16h handler for TrLit project		 |
; This program is errorfree for compiling by A86 v4.02 assembler |
;=================================================================

	.286		; Mozhet i sgoditsja kogda

MMK:	jmp	Init	; Jump to initializing module

; Data must be in code segment so it won't be thrown away with Install code.
; Normaly JMP Init takes 3 bytes, so let's use it for our needs ;))

True	EQU	0	; 00000000b
False	EQU	0FFh	; 11111111b
PMK	EQU	0A4h	; DTA & formated par. reverce location within PSP block
MK	EQU	PMK+2

sngl	DB	?	; like var sngl: Boolean; in Pascal

;;c_lock	DB	?	; [100h-MK+2] => [Caps Lock] status in Convert1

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
	mov	al,[k1-MK]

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
	mov	byte [scan-MK],0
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

   K0E: or	cl,cl		; na 1 byte koroche chem CMP CL,0
	jnz	OutKey

   K5E: mov	[sngl-MK],False
	mov	[k1-MK],ah	; k:=ReadKey
	DB	0B1h
kk	DB	?		; [kk-MK] =>> OutKey(kk)

OutKey:				; CL must contanes ASCII befor
	mov	ah,05h		; Insert Key into the buffer function
	DB	0B5h	; MOV CH,<scan>
scan	DB	?	; Scancode. DO NOT change insted of [à]/[ð] keys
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
	DB	0B0h
k1	DB	?		; [k1-MK] =>> MOV AL,k1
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
   F3E:	mov	al,[k1-MK]	; vosstanavlivaet AL:=k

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

   C3E:	or	al,al		; like CMP AL,0 but by 1 byte smaller
	jz	C4E
	mov	cl,al
	mov	[kk-MK],cl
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
	pushf			; DO NOT popf this one
	DB	09Ah		;
OldInt09	DD	?	; CALL FAR OldInt09 calling at first

	push	ds		; saves preinterrupt DATE segment
	push	ax		;
	push	bx		; DO NOT use any other registers
	push	cx		;	within INT 09h !!

	push	cs		;
	pop	ds		; DATE segment := CODE segment

	mov	ah,12h
	int	16h
	test	al,10h		; proverjaet statys [Scroll Lock] klavishi
	jz	@en1
	and	al,40h		; proverjaet statys [Caps Lock] klavishi
	mov	[100h-MK+2],al	; c_lock
	
	mov	ah,11h
	int	16h
	jz	C4E		; proverjaet na nalichie simvola v byffere
	cmp	al,0Dh		; propyskaet klavishy [Enter]
	je	@md1
	cmp	al,09h		; propyskaet klavishy [Tab]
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
	je	C4E
	call	ReadKey
  @en1:	mov	[sngl-MK],True
	jmp	short	C4E

  @md0:	cmp	al,20h		; nizhnjaja granica (#32)
	jb	C4E
	cmp	al,7Fh		; verhnjaja granica (#127)
	ja	C4E
  @md1:	cmp	[sngl-MK],True
	je	@then

	call	Convert2
	cmp	[sngl-MK],True
	je	C4E		; To end of INT 09h
	jmp	Convert1	; If not sngl then Convert1 and goto the
				;	end of INT 09h

 @then:	call	ReadKey		; Reads the key from the buffer
	mov	[k1-MK],al	; like k:=ReadKey
	jmp	Convert1	; Converts them and wrote into the buffer
				; INT 09h ends within Convert1 !!

;========================================================================
NewInt16:		; NOT fully compateable with versions befor 2.30
	cmp	ax,'Tr'
	jne	@norm
	cmp	bx,'Lt'
	jne	@norm
	or	cl,cl		; Installation check function
	jnz	@one
	mov	ax,00E9h	; Installed version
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
 @norm:	DB	0EAh		;
OldInt16	DD	?	; JMP FAR OldInt16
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
	je	S1E	; insted of IF E  ret

@AErr:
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

	lea     dx,USucc
	call    @Disp
	xor     al,al		; ERRORLEVEL=00 ( All right )
	jmp	short	Terminate

Detect:
	xor	cl,cl		; like MOV CL,0 but faster
	call	TrAPI
	cmp	dx,1234h	; TrLit installed?
	jne	Install		; No, let's do it
	call	Bin2Dex		; Yes, installation error
	lea	dx,IErrMes
	call	@Disp
	mov	al,01		; ERRORLEVEL=01 ( Some TrLit version
				;   alredy installed )
Terminate:
	mov	ah,4Ch		; Terminates installation with ERRORLEVEL=AL
	int	21h

@UErr1:
	lea	dx,UErr1
	call	@Disp
	mov	al,02		; ERRORLEVEL=02 ( TrLit not detected )
	jmp	short	Terminate

@UErr2:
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
	lea	dx,ISucMes
	call	@Disp

	;====================================================
	;	Moves TSR module begining from cs:005Ch
	; DO NOT use any input/output functions after this!!
	;====================================================
	lea	cx,Granica-103h	; TSR length
	mov	si,102h		; Nachal'nij address otkyda
	mov	di,5Ch		; Nachal'nij address kyda
	cld
    rep	movsb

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
	or	ax,ax		; proverka na vshivost' ;))
	jz	@Cont		; esli Env. net, to i osvobozhdat' nechego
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
	inc	bx
	inc	bx		; Tak na 1 byte koroche ;))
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
	mov	ah,9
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
	DB	'Upper and low case of the chars are identical.',0D,0A,'$'

ISucMes:
	DB	'TrLit version 2.33 freeware installed successful.',0D,0A
	DB	'For switch between languages use [Scroll Lock] key.',0D,0A
	DB	'Copyright by Rostislav Krasny, Israel 1998.',0D,0A,'$'

IErrMes	DB	'Resident TrLit version 0.00 detected, installation canceled.',0D,0A,07,'$'
AErr	DB	'Wrong argument, program terminated.',0D,0A,07,'$'
UErr1	DB	'TrLit not detected.',0D,0A,07,'$'
UErr2	DB	'INT 09h/16h hooked after me, cannot uninstall.',0D,0A,07,'$'
USucc	DB	'TrLit has been uninstalled successful.',0D,0A,'$'
