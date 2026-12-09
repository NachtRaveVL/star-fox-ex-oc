;***************************************************************************
;*                                                                         *
;*                             Star Fox CD                                 *
;*                             -----------                                 *
;*                     Emerald Softworks & Team SFCD                       *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*   File: MSUDRV.ASM                                                      *
;*_________________________________________________________________________*
;*                                                                         *
;*   Descr: MSU-1 driver.                                                  *
;*_________________________________________________________________________*
;*                                                                         *
;*   Date: 23/9/24                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*   Author(s):                                                            *
;*        Sunlit                                                           *
;*                                                                         *
;***************************************************************************
	INCPUBLICS	msu1\msudrv.ext

; see MSUMACS.inc for usage
;-------------------------------------------------------------
; plays an MSU-1 track
; A - audiostate
; X - track to play
msuplay_l
	a8i16
	pha
	jsr	msupresent
	pla
	bcc	.donemsuplayback
	stz	msu_volume	;Shut chip off
	stz	msu_control
	stz	msufadeflag

	stx	msu_track	; Load track

.msuaudiobusyloop
	bit	msu_status ; Is the audio busy flag set?
	bvs	.msuaudiobusyloop ; Loop until it isn't

	pha	; Save audiostate to stack
	lda	#255 ; divisible by 3 ;248 ; divisible by 8 ;$FE	; Set volume
	sta	curmsuvolume
	sta	msu_volume
	pla	; Pull audiostate and start playing music
	sta	msu_control

	; ERROR CHECK (optional)
	lda msu_status
	bit #status_trackmissing
	beq .donemsuplayback ; error bit set?
.msufailed
	stz	msu_volume	; Mute MSU-1 to avoid loud buzzing on hardware
.donemsuplayback
	rtl
;-------------------------------------------------------------
; Preserve whether the active track was playing and repeating.
msupause_l
	php
	a8
	stz	msupausestate
	jsr	msupresent
	bcc	.done
	lda	msu_status
	bit	#status_audioplaying
	beq	.done
	and	#status_audioplaying!status_audiorepeat
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	sta	msupausestate
	stz	msu_control
.done
	plp
	rtl

msuresume_l
	php
	a8
	lda	msupausestate
	beq	.done
	sta	msu_control
	stz	msupausestate
.done
	plp
	rtl

; Check the full S-MSU1 signature before polling an optional device.
msupresent
	a16
	lda	msu_id
	cmp	#$2d53
	bne	.missing
	lda	msu_id3
	cmp	#$534d
	bne	.missing
	lda	msu_id5
	cmp	#$3155
	bne	.missing
	a8
	sec
	rts
.missing
	a8
	clc
	rts
