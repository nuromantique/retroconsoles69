; retro console programming 2026 - NESBoats MW RF GC 

; Define NES cartridge Header
.segment "HEADER"
INES_MAPPER = 0 ; 0 = NROM
INES_MIRROR = 0 ; 0 = horizontal mirroring, 1 = vertical mirroring
INES_SRAM   = 0 ; 1 = battery backed SRAM at $6000-7FFF

.byte 'N', 'E', 'S', $1A ; ID 
.byte $02 ; 16k PRG bank count
.byte $01 ; 8k CHR bank count
.byte INES_MIRROR | (INES_SRAM << 1) | ((INES_MAPPER & $f) << 4)
.byte (INES_MAPPER & %11110000)
.byte $0, $0, $0, $0, $0, $0, $0, $0 ; padding

; Import both the background and sprite character sets

.segment "TILES"
.incbin "NESBoats.chr"

; Define NES interrupt vectors

.segment "VECTORS"
.word nmi
.word reset
.word irq

; Zero Page Memory (256 bytes)

.segment "ZEROPAGE"

time: .res 1
lasttime: .res 1

lives: .res 1 ; 02
player_dead: .res 1 ; 03
score: .res 1

boss_lives: .res 1 ; 04

should_title: .res 1
should_gameover: .res 1
should_win: .res 1

box_id: .res 1
box_dir: .res 2

looppos: .res 1



; OAM - copied to VRAM in NMI routine

.segment "OAM"
oam: .res 256	; sprite OAM data

; include files

.include "neslib.s"
.include "titleletters.s"

.import famistudio_update
.import audio_init
.import audio_game_screen
.import audio_death_screen
.import audio_boat_damaged
.import audio_box_breaking
.import audio_shooting_enemy
.import audio_shooting_player
.import audio_stop

; Remainder of normal RAM area

.segment "BSS"
palette: .res 32 ; current palette buffer


; ----------- MAIN -----------------

.segment "CODE"

.proc reset
	sei			; mask interrupts
	lda #0
	sta PPU_CONTROL	; disable NMI
	sta PPU_MASK	; disable rendering
	sta APU_DM_CONTROL	; disable DMC IRQ
	lda #40
	sta JOYPAD2		; disable APU frame IRQ

	cld			; disable decimal mode
	ldx #$FF
	txs			; initialise stack

	; wait for first vBlank
	bit PPU_STATUS
wait_vblank:
	bit PPU_STATUS
	bpl wait_vblank

	; clear all RAM to 0
	lda #0
	ldx #0
clear_ram:
	sta $0000,x
	sta $0100,x
	sta $0200,x
	sta $0300,x
	sta $0400,x
	sta $0500,x
	sta $0600,x
	sta $0700,x
	inx
	bne clear_ram

	; place all sprites offscreen at Y=255

	lda #0 ;on first pass, should be title screen
	sta should_gameover
	sta should_win

	lda #1
	sta should_title

	lda #255
	ldx #0
clear_oam:
	sta oam,x
	inx
	inx
	inx
	inx
	bne clear_oam

; wait for second vBlank
wait_vblank2:
	bit PPU_STATUS
	bpl wait_vblank2
	
	; NES is initialized and ready to begin
	; - enable the NMI for graphical updates and jump to our main program
	lda #%10001000
	sta PPU_CONTROL
	jmp main
.endproc

; NMI Routine - called every vBlank

.segment "CODE"
.proc nmi
	; save registers
	pha
	txa
	pha
	tya
	pha

	; incrememt our time tick counter
	inc time

	bit PPU_STATUS
	; transfer sprite OAM data using DMA
	lda #>oam
	sta SPRITE_DMA

	; transfer current palette to PPU
	vram_set_address $3F00
	ldx #0 ; transfer the 32 bytes to VRAM
@loop:
	lda palette, x
	sta PPU_VRAM_IO
	inx
	cpx #32
	bcc @loop

	; write current scroll and control settings
	lda #0
	sta PPU_VRAM_ADDRESS1
	sta PPU_VRAM_ADDRESS1
	lda ppu_ctl0
	sta PPU_CONTROL
	lda ppu_ctl1
	sta PPU_MASK

	; flag PPU update complete
	ldx #0
	stx nmi_ready

	jsr famistudio_update
	; restore registers and return
	pla
	tay
	pla
	tax
	pla
	rti
.endproc

; IRQ Clock Interrupt Routine

.segment "CODE"
irq:
	rti


    ; ----------------------- GAMELOOP -----------------------

 .segment "CODE"
 .proc main
 	; main application - rendering is currently off
	lda #0

 	; initialize palette table
 	ldx #0
paletteloop:
	lda default_palette, x
	sta palette, x
	inx
	cpx #32
	bcc paletteloop

	jsr audio_init
resetgame:
	
	lda #255
	ldx #0
	clear_sprites:
		sta oam,x
		inx
		inx
		inx
		inx
		bne clear_sprites

	lda #VBLANK_NMI|BG_0000|OBJ_0000
   	sta ppu_ctl0
   	lda #BG_ON|OBJ_ON
   	sta ppu_ctl1

	jsr display_title_screen ; draw the title scre
	
	jsr ppu_update

	; wait for a gamepad button to be pressed
titleloop: ; initialisation
	jsr gamepad_poll
	lda gamepad
	and #PAD_A|PAD_B|PAD_START|PAD_SELECT 

	beq titleloop ; if no button pressed, loop back and check again

 	ldx #$00

restore_palette: ; restore to default palette because i jumbled it around in the title screen
    lda default_palette,x
    sta palette,x
    inx
    cpx #32
    bne restore_palette

	lda #255
	ldx #0
	clear_sp:  ; clear sprites (namely the title screen tiles) from OAM, shit gets weird otherwise
		sta oam,x
		inx
		inx
		inx
		inx
		bne clear_sp


	; set the number of lives and player dead flag
	lda #3
	sta lives
	lda #0
	sta player_dead
	lda #0
	sta score

	; display the player's ship
	; set the Y position (byte 0) of all four parts of the player ship
	lda #196
	sta oam
	lda #204
	sta oam + 4
	
	; set the index number (byte 1) of the sprite pattern
	ldx #0
	stx oam+1
	ldx #1
	stx oam+5
	
	; set the sprite attributes (byte 2)
	lda #%00000000
	sta oam+2
	sta oam+6
	
	; set the X position (byte 3)  of all four parts of the player ship
	lda #120
	sta oam+3
	sta oam+7

	; spawns the boxes and the boss and displays the HUD
	jsr spawn_enemy
	jsr spawn_boss
	jsr hud

	; set the initial direction of the enemy
	lda #0
	sta $67

	lda #0
	sta $68

	lda #VBLANK_NMI|BG_0000|OBJ_1000
   	sta ppu_ctl0
	jsr ppu_update

	jsr audio_game_screen

mainloop:
	lda time
	; ensure the time has actually changed
	cmp lasttime
	beq mainloop
	; time has changed update the lasttime value
	sta lasttime

	; update the game
	jsr player_actions
	jsr move_player_bullet
	jsr boss_shoot
	
	; check if the player is dead or the boss is dead and reset the game if so
	lda lives
	cmp #0
	beq gameover

	lda boss_lives
	cmp #0
	beq win

	; update the enemy and boss logic and hud
	jsr loop_through_boxes
	jsr move_boss
	
	jsr move_boss_bullet
	jsr boss_bullet_collision
	jsr update_lives
	jsr update_score

 	jmp mainloop
gameover:
	lda #0
	sta should_title
	sta should_win


	lda #1
	sta should_gameover

	jsr audio_death_screen
	jmp resetgame

win:
	lda #0
	sta should_title
	sta should_gameover

	lda #1
	sta should_win
	jsr audio_stop
	jmp resetgame

.endproc


;*****************************************************************
; ENEMY LOGIC
;*****************************************************************

.segment "CODE"
.proc spawn_enemy
	lda #100
	sta oam+236
	
	; set the index number (byte 1) of the sprite pattern
	ldx #11
	stx oam+237
	
	; set the sprite attributes (byte 2)
	lda #%00001000
	sta oam+238
	
	; set the X position (byte 3)
	lda #120
	sta oam+239

	lda #150
	sta oam+240
	
	; set the index number (byte 1) of the sprite pattern
	ldx #11
	stx oam+241
	
	; set the sprite attributes (byte 2)
	lda #%00001000
	sta oam+242
	
	; set the X position (byte 3)  
	lda #200
	sta oam+243
.endproc

.segment "CODE"

.proc loop_through_boxes
	ldx #0
loop:
	stx box_id
	jsr move_enemy
	ldx box_id
	inx
	cpx #2
	bne loop
	rts
.endproc

.proc move_enemy

	; bullet dimensions for collision detection
	lda oam + 44
	sta cy1
	lda oam + 47
	sta cx1
	lda #4
	sta ch1
	lda #4
	sta cw1

	ldx box_id
	bne second_box
		ldy #236
		jmp get_dir
	second_box:
		ldy #240
	get_dir:
		lda box_dir,x
		bne:+
			jmp move_left
	:
		jmp move_right

move_left:
		; move the enemy left
		lda oam + 3,y
		sec
		sbc #1
		sta oam + 3,y
		lda oam + 3,y
		cmp #20
		bne :+
			lda #1
			sta box_dir,X
		:
		jmp player_enemy_collision
		jmp exit

move_right:
		; move the enemy right
		lda oam + 3,y
		clc
		adc #6 ; allow with width of ship
		cmp #220
		bne :+
			lda #0
			sta box_dir,X
		:
		lda oam + 3,y	 ; get current X of ship
		clc
		adc #1
		sta oam + 3,y
		cpx #0
		
		jmp player_enemy_collision
		
		jmp exit

player_enemy_collision:
	lda player_dead
	cmp #0 ; check the player is not currently dead
	;bne enemy_collision
	lda oam ; get player Y
	clc
	adc #16 ; add on the enemies height
	cmp oam,y ; is the enemy level with the player
	bcc enemy_collision

	lda oam,y ; get enemy Y
	clc
	adc #8 ; add on the enemies height
	cmp oam ; is the enemy level with the player
	bcc enemy_collision

	lda oam+3 ; get the players X position	
	clc
	adc #8 ; add on the width of the player
	cmp oam+3,y ; is the enemies X larger than the player plus it's width?
	bcc enemy_collision

	lda oam+3,y ; get the enemy X position
	clc
	adc #8 ; add on it's width
	cmp oam+3 ; is the enemies X plus it's width smaller than the player's X position
	bcc enemy_collision

	; decrease lives if the player has collided
	dec lives
	dec score
	lda score
	bpl :+
		lda #0
		sta score
	:
	lda #1
	sta player_dead

	lda #$FF
	sta oam,y ; hide box
	jsr audio_box_breaking

enemy_collision:

	; check for collision between the player bullet and the enemy
	lda oam,y
	sta cy2
	lda oam + 3,y
	sta cx2
	lda #8
	sta ch2
	sta cw2
	jsr collision_test
	bcc exit

	; hide the enemy sprite 
	lda #$FF
	sta oam + 44


exit:
	
	rts
	
		
.endproc


;*****************************************************************
; BOSS LOGIC
;*****************************************************************

.segment "CODE"
.proc spawn_boss

	lda #7
	sta boss_lives

;load left side
	lda #50
	sta oam + 12
	lda #$03
	sta oam + 13
	lda #%00001001
	sta oam + 14
	lda #180
	sta oam + 15

	lda #58
	sta oam + 16
	lda #$05
	sta oam + 17
	lda #%00001001
	sta oam + 18
	lda #180
	sta oam + 19

	lda #66
	sta oam +20
	lda #$07
	sta oam +21
	lda #%00001001
	sta oam +22
	lda #180
	sta oam +23

	lda #74
	sta oam +24
	lda #$09
	sta oam +25
	lda #%00001001
	sta oam +26
	lda #180
	sta oam +27

;load right side

	lda #50
	sta oam + 28
	lda #$04
	sta oam + 29
	lda #%00001001
	sta oam + 30
	lda #188
	sta oam + 31

	lda #58
	sta oam + 32
	lda #$06
	sta oam + 33
	lda #%00001001
	sta oam + 34
	lda #188
	sta oam + 35

	lda #66
	sta oam + 36
	lda #$08
	sta oam + 37
	lda #%00001001
	sta oam +38
	lda #188
	sta oam + 39

	lda #74
	sta oam + 40
	lda #10
	sta oam + 41
	lda #%00001001
	sta oam + 42
	lda #188
	sta oam + 43
	

.endproc

.segment "CODE"
.proc move_boss

	; bullet dimensions for collision detection
	lda oam + 44
	sta cy1
	lda oam + 47
	sta cx1
	lda #4
	sta ch1
	lda #4
	sta cw1

	lda $69
	cmp #0
	beq move_left
	jmp move_right

move_left:
		
		lda #0
		sta $69

		lda oam + 15
		sec
		sbc #1
		sta oam + 27
		sta oam + 23
		sta oam + 19
		sta oam + 15

		lda oam + 31
		sec
		sbc #1
		sta oam + 43
		sta oam + 39
		sta oam + 35
		sta oam + 31

		lda oam + 15
		cmp #0
		beq move_right
		jmp player_enemy_collision
		;jmp boss_bullet_collision
		;jmp enemy_collision
		jmp exit

move_right:
		lda #1
		sta $69
		lda oam + 15
		clc
		adc #1
		sta oam + 27
		sta oam + 23
		sta oam + 19
		sta oam + 15
		
		lda oam + 31
		clc
		adc #1
		sta oam + 43
		sta oam + 39
		sta oam + 35
		sta oam + 31

		lda oam + 31
		clc
		adc #6 ; allow with width of ship
		cmp #250
		beq move_left
		jmp player_enemy_collision
		;jmp boss_bullet_collision
		;jmp enemy_collision
		jmp exit

player_enemy_collision:
	lda player_dead
	cmp #0 ; check the player is not currently dead
	bne enemy_collision

	lda oam ; get player Y
	clc
	adc #8 ; add on the enemies height
	cmp oam + 12 ; is the enemy level with the player
	bcc enemy_collision

	lda oam + 12 ; get enemy Y
	clc
	adc #32 ; add on the enemies height
	cmp oam ; is the enemy level with the player
	bcc enemy_collision

	lda oam+3 ; get the players X position	
	clc
	adc #8 ; add on the width of the player
	cmp oam+15 ; is the enemies X larger than the player plus it's width?
	bcc enemy_collision

	lda oam+15 ; get the enemy X position
	clc
	adc #16 ; add on it's width
	cmp oam+3 ; is the enemies X plus it's width smaller than the player's X position
	bcc enemy_collision

	dec lives
	dec score
	lda score
	bpl :+
		lda #0
		sta score
	:
	lda #1
	sta player_dead

	

enemy_collision:
		lda oam + 12
		sta cy2
		lda oam + 15
		sta cx2
		lda #32
		sta ch2
		lda #16
		sta cw2
		jsr collision_test
		bcc exit

		lda #$FF
		sta oam + 44 ; hide bullet
		dec boss_lives
		jsr audio_boat_damaged
		inc score

		lda boss_lives
		cmp #0
		beq boss_dead
		jmp exit

boss_dead:
	; hide boss
		lda #$FF
		sta oam + 12 
		sta oam + 16
		sta oam + 20 
		sta oam + 24 
		sta oam + 28
		sta oam + 32
		sta oam + 36
		sta oam + 40

exit:
	rts
	
		
.endproc

.segment "CODE"

.proc boss_shoot
	jsr audio_shooting_enemy
	lda oam + 48 ; get Y of boss bullet
		cmp #$FF ; see if the sprite is not in use
		bne exit
			; sprite is available, place bullet
			lda oam + 12
			clc
			adc #32 
			sta oam + 48 ; set bullet Y

			lda #$02
			sta oam + 49

			lda #%00001011
			sta oam + 50 ; set attributes

			lda oam + 15
			clc
			adc #6
			sta oam + 51 ; get boss X position



exit:
	rts
.endproc


.segment "CODE"
.proc boss_bullet_collision

	lda oam + 48
	sta cy1
	lda oam + 51
	sta cx1
	lda #4
	sta ch1
	lda #4
	sta cw1

	lda oam
	sta cy2
	lda oam + 3
	sta cx2
	lda #16
	sta ch2
	lda #8
	sta cw2
	jsr collision_test
	bcc exit

	lda #$FF
	sta oam + 48

	dec lives
	dec score
	lda score
	bpl :+
		lda #0
		sta score
	:

	
	
	lda #196
	sta oam
	lda #204
	sta oam + 4
	
	; set the index number (byte 1) of the sprite pattern
	ldx #0
	stx oam+1
	ldx #1
	stx oam+5
	
	; set the sprite attributes (byte 2)
	lda #%00000000
	sta oam+2
	sta oam+6
	
	; set the X position (byte 3)  of all four parts of the player ship
	lda #120
	sta oam+3
	sta oam+7


exit: 
	rts

.endproc

;*****************************************************************
; Check for the game controller, move the player or fire a bullet
;*****************************************************************
.segment "CODE"

.proc player_actions
	lda player_dead
	cmp #1
	beq died
	jmp input

died:

	lda #196
	sta oam
	lda #204
	sta oam + 4
	
	; set the index number (byte 1) of the sprite pattern
	ldx #0
	stx oam+1
	ldx #1
	stx oam+5
	
	; set the sprite attributes (byte 2)
	lda #%00000000
	sta oam+2
	sta oam+6
	
	; set the X position (byte 3)  of all four parts of the player ship
	lda #120
	sta oam+3
	sta oam+7


	lda #0
	sta player_dead
	jmp input



input:
	jsr gamepad_poll
	lda gamepad
	and #PAD_L
	beq not_gamepad_left
		; game pad has been pressed left
		lda oam + 3 ; get current x of ship
		cmp #0
		beq not_gamepad_left
		; subtract 1 from the ship position
		sec
		sbc #2
		; update the four sprites that make up the ship
		sta oam + 3
		sta oam + 7
		
not_gamepad_left:
	lda gamepad
	and #PAD_U ; PRESSING UP
	beq not_gamepad_up
		; gamepad has been pressed right
		lda oam
        cmp #0
        beq not_gamepad_up
        sec
        sbc #2
        sta oam
		lda oam+4
		sec
		sbc #2
		sta oam + 4

not_gamepad_up:
    lda gamepad ; PRESSING DOWN
    and #PAD_D
    beq not_gamepad_down
        lda oam
		adc #6
        cmp #240
        beq not_gamepad_down
		lda oam
        clc
        adc #2
        sta oam
		lda oam + 4
		clc
		adc #2
		sta oam+4

not_gamepad_down:
	lda gamepad
    and #PAD_R ; PRESSING RIGHT
    beq not_gamepad_right
       ; gamepad has been pressed right
		lda oam + 3 ; get current X of ship
		clc
		adc #6 ; allow with width of ship
		cmp #254
		beq not_gamepad_right
		lda oam + 3 ; get current X of ship
		clc
		adc #2
		; update the four sprites that make up the ship
		sta oam + 3
		sta oam + 7
		
not_gamepad_right:
	lda gamepad
	and #PAD_A
	beq not_gamepad_a
		
		; gamepad A button has been pressed
		lda oam + 44 ; get Y of player bullet
		cmp #$FF ; see if the sprite is not in use
		bne not_gamepad_a
		jsr audio_shooting_player
			; sprite is available, place bullet
			lda oam ; get player Y position
			sec
			sbc #1
			sta oam + 44 ; set bullet Y
			lda #$02
			sta oam + 45 ; set sprite pattern 4
			lda #%00001010
			sta oam + 46 ; set attributes
			lda oam + 3 ; get player X position
			clc
			adc #3 ; centre bullet on player
			sta oam + 47 ; set bullet X position
not_gamepad_a:

	lda gamepad
	and #PAD_START
        beq NOT_START
        pauseLogic:
        php

        lda #1
        sta pause

            pressingStart:
                jsr gamepad_poll
                lda gamepad
                and #PAD_START
                bne pressingStart

            gamepaused:
                jsr gamepad_poll
                lda gamepad
                and #PAD_START
                beq gamepaused

            releasingStart:
                jsr gamepad_poll
                lda gamepad
                and #PAD_START
                bne releasingStart

        lda #0 
        sta pause

        plp
		
		NOT_START:
        lda #1
        sta nmi_ready

	rts
.endproc

;*****************************************************************
; Check for the game controller, move the player or fire a bullet
;*****************************************************************
.segment "CODE"

.proc move_player_bullet
	lda oam + 44
	cmp #$FF ; see if bullet sprite is on screen
	beq @exit
		; bullet is on screen, move it up
		sec
		sbc #4
		sta oam + 44
		bcs @exit
			; value carried so we have gone off the top of the screen
			; hide bullet
			lda #$FF
			sta oam + 44

@exit:
	rts
.endproc

.segment "CODE"

.proc move_boss_bullet
	lda oam + 48
	cmp #$FF ; see if bullet sprite is on screen
	beq @exit
		; bullet is on screen, move it down
		lda oam + 48
		clc
		adc #4
		sta oam + 48
		lda oam + 48
		cmp #242 ; divisible by 4
		bne @exit
			; value carried so we have gone off the bottom of the screen
			; hide bullet
			lda #$FF
			sta oam + 48
@exit:
	rts
.endproc

; -------------- HUD ----------------

.segment "CODE"
.proc hud

setup_hud:
	; set the 4 bytes for the first life sprite
	lda #10
	sta oam + 52

	lda #$0F
	sta oam + 53

	lda #%00000000
	sta oam + 54

	lda #10
	sta oam + 55

	; set the 4 bytes for the second life sprite
	lda #10
	sta oam + 56

	lda #$0F
	sta oam + 57

	lda #%00000000
	sta oam + 58

	lda #17
	sta oam + 59

	; set the 4 bytes for the third life sprite
	lda #10
	sta oam + 60

	lda #$0F
	sta oam + 61

	lda #%00000000
	sta oam + 62

	lda #24
	sta oam + 63



	; score

	; second 0
	lda #10
	sta oam + 244

	lda #$30
	sta oam + 245

	lda #%00001010
	sta oam + 246

	lda #240
	sta oam + 247

	; first 0
	lda #10
	sta oam + 248

	lda #$30
	sta oam + 249

	lda #%00001010
	sta oam + 250

	lda #235
	sta oam + 251

	; first digit 
	lda #10
	sta oam + 252

	lda #$30
	sta oam + 253

	lda #%00001010
	sta oam + 254

	lda #230
	sta oam + 255

	rts
.endproc


.segment "CODE"
.proc update_lives

	lda lives ; load the number of lives remaining
	cmp #2 ; if 2 lives remaining remove one from the hud
	beq two_lives
	cmp #1 ; if 1 life remaining remove another from the hud
	beq one_life

	jmp exit

two_lives:
	lda #%00001010
	sta oam + 62
	jmp exit

one_life:
	lda #%00001010
	sta oam + 58
	jmp exit

exit:
	rts
.endproc


.segment "CODE"
.proc update_score

	lda score
	cmp #0
	beq score_0

	lda score
	cmp #1
	beq score_1

	lda score
	cmp #2
	beq score_2

	lda score
	cmp #3
	beq score_3

	lda score
	cmp #4
	beq score_4

	lda score
	cmp #5
	beq score_5

	lda score
	cmp #6
	beq score_6

	lda score
	cmp #7
	beq score_7

	lda score
	cmp #8
	beq score_8

	lda score
	cmp #9
	beq score_9
	jmp exit

score_0:
	lda #$30
	sta oam + 253
	jmp exit

score_1:
	lda #$31
	sta oam + 253
	jmp exit

score_2:
	lda #$32
	sta oam + 253
	jmp exit

score_3:
	lda #$33
	sta oam + 253
	jmp exit

score_4:
	lda #$34
	sta oam + 253
	jmp exit

score_5:
	lda #$35
	sta oam + 253
	jmp exit

score_6:
	lda #$36
	sta oam + 253
	jmp exit

score_7:
	lda #$37
	sta oam + 253
	jmp exit

score_8:
	lda #$38
	sta oam + 253
	jmp exit

score_9:
	lda #$39
	sta oam + 253
	jmp exit

exit:
	rts

.endproc


;*****************************************************************
; murt title screen things
;*****************************************************************

.segment "CODE"

; displays one of three screens depending on gamestate
; loads and displays tiles from tileletters.s 
; switches palette too (which gets switched back in the main titleloop)

.proc display_title_screen
	jsr ppu_off ; Wait for the screen to be drawn and then turn off drawing

	jsr clear_nametable ; Clear the 1st name table

	; I know what you're thinking, viewer. You're thinking "Morten, this is ridiculous. Surely there is a quicker and easier way to do this." And viewer,
	; While that may be true,
	; I don't care
	; check three reserved bytes: if the first is 1, then show title, if the second is 1, then show gameover, if the third is 1, then show win

	lda should_title
	cmp #1
	bne check_gameover
	jmp titlescreen

check_gameover:
	lda should_gameover
	cmp #1
	bne check_win
	jmp gameover

check_win:
	lda should_win
	cmp #1
	bne done
	jmp gamewin

done:
	jsr ppu_update
	rts

	; ------------------------------------------------------------- TITLE SCREEN
titlescreen:

	; took a lot of evil fucking around and looking on the internet but basically reads in a predefined string with attached tile values from titleletters.ss
	; BOAT GOES HERE

    ldx #$00 ; counter

palette_loop: ; overwrite default with titlescreen palette
    lda initial_palette,x
    sta palette+16,x
    inx
    cpx #$04
    bne palette_loop

	ldx #$00

spriteload:
	lda hello,x		; Loads one of four values into $0200,x:
	sta $0200,x 		; x-value, tile #, flip options, y-value
	inx
	cpx #$3C	; Loop 60 times (for all 4 bytes of all titlescreen tiles)
	bne spriteload

	lda #%10010000		; Enable NMI on vblank, and use
	sta $2000		; $1000 as background tile address

	lda #%00011110		; Turn on sprites, background,
	sta $2001		; and clipping for both


	jsr ppu_update ; Wait until the screen has been drawn
	rts

gameover:

	ldx #$00

spriteload_lose:

	lda gamelosetext,x		; Loads one of four values into $0200,x:
	sta $0200,x 		; x-value, tile #, flip options, y-value
	inx
	cpx #$58	; Loop 68 times 
	bne spriteload_lose

	lda #%10010000		; Enable NMI on vblank, and use
	sta $2000		; $1000 as background tile address

	lda #%00011110		; Turn on sprites, background,
	sta $2001		; and clipping for both


	; ---------- score number
	; can load position and attributes outside of the bigahh if statement (bytes 1, 3, 4)

	lda #98
	sta oam + 252

	lda #%00000000
	sta oam + 254

	lda #132
	sta oam + 255

	; second 0
	lda #98
	sta oam + 244

	lda #$30
	sta oam + 245

	lda #%00000000
	sta oam + 246

	lda #142
	sta oam + 247

	; first 0
	lda #98
	sta oam + 248

	lda #$30
	sta oam + 249

	lda #%00000000
	sta oam + 250

	lda #152
	sta oam + 251

	lda score
	cmp #1
	beq score_1lose

	lda score
	cmp #2
	beq score_2lose

	lda score
	cmp #3
	beq score_3lose

	lda score
	cmp #4
	beq score_4lose

	lda score
	cmp #5
	beq score_5lose

	lda score
	cmp #6
	beq score_6lose

	lda score
	cmp #7
	beq score_7lose

	lda score
	cmp #8
	beq score_8lose

	lda score
	cmp #9
	beq score_9lose
	jmp exit

score_1lose:
	lda #$31
	sta oam + 253
	jmp exit

score_2lose:
	lda #$32
	sta oam + 253
	jmp exit

score_3lose:
	lda #$33
	sta oam + 253
	jmp exit

score_4lose:
	lda #$34
	sta oam + 253
	jmp exit

score_5lose:
	lda #$35
	sta oam + 253
	jmp exit

score_6lose:
	lda #$36
	sta oam + 253
	jmp exit

score_7lose:
	lda #$37
	sta oam + 253
	jmp exit

score_8lose:
	lda #$38
	sta oam + 253
	jmp exit

score_9lose:
	lda #$39
	sta oam + 253
	jmp exit

exit:

	ldx #$00

palette_loop_lose:
    lda initial_palette,x
    sta palette+16,x
    inx
    cpx #$04
    bne palette_loop_lose


	jsr ppu_update ; Wait until the screen has been drawn
	rts

gamewin:

    ldx #$00

spriteload_win:

	lda gamewintext,x		; Loads one of four values into $0200,x:
	sta $0200,x 		; x-value, tile #, flip options, y-value
	inx
	cpx #$44	; Loop 68 times 
	bne spriteload_win

	lda #%10010000		; Enable NMI on vblank, and use
	sta $2000		; $1000 as background tile address

	lda #%00011110		; Turn on sprites, background,
	sta $2001		; and clipping for both


	; ---------- score number
	; can load position and attributes outside of the bigahh if statement (bytes 1, 3, 4)

	lda #98
	sta oam + 252

	lda #%00000000
	sta oam + 254

	lda #132
	sta oam + 255

	; second 0
	lda #98
	sta oam + 244

	lda #$30
	sta oam + 245

	lda #%00000000
	sta oam + 246

	lda #142
	sta oam + 247

	; first 0
	lda #98
	sta oam + 248

	lda #$30
	sta oam + 249

	lda #%00000000
	sta oam + 250

	lda #152
	sta oam + 251

	lda score
	cmp #1
	beq score_1win

	lda score
	cmp #2
	beq score_2win

	lda score
	cmp #3
	beq score_3win

	lda score
	cmp #4
	beq score_4win

	lda score
	cmp #5
	beq score_5win

	lda score
	cmp #6
	beq score_6win

	lda score
	cmp #7
	beq score_7win

	lda score
	cmp #8
	beq score_8win

	lda score
	cmp #9
	beq score_9win
	jmp exitwin

score_1win:
	lda #$31
	sta oam + 253
	jmp exitwin

score_2win:
	lda #$32
	sta oam + 253
	jmp exitwin

score_3win:
	lda #$33
	sta oam + 253
	jmp exitwin

score_4win:
	lda #$34
	sta oam + 253
	jmp exitwin

score_5win:
	lda #$35
	sta oam + 253
	jmp exitwin

score_6win:
	lda #$36
	sta oam + 253
	jmp exitwin

score_7win:
	lda #$37
	sta oam + 253
	jmp exitwin

score_8win:
	lda #$38
	sta oam + 253
	jmp exitwin

score_9win:
	lda #$39
	sta oam + 253
	jmp exitwin

exitwin:

	ldx #$00

palette_loop_win:
    lda initial_palette,x
    sta palette+16,x
    inx
    cpx #$04
    bne palette_loop_win


	jsr ppu_update ; Wait until the screen has been drawn
	rts

.endproc




.segment "CODE"
.proc box_logic
	ldx #0

loop:
	jsr move_box
	cpx #1
	bne loop
	rts

.endproc



.proc move_box

.endproc





;*****************************************************************
; Our default palette table has 16 entries for tiles and 16 entries for sprites
;*****************************************************************

.segment "RODATA"
default_palette:
.byte $11,$15,$26,$37 ; bg0 purple/pink
.byte $11,$19,$29,$39 ; bg1 green
.byte $11,$11,$21,$31 ; bg2 blue
.byte $11,$00,$10,$30 ; bg3 greyscale

.byte $11,$06,$17,$37 ; sp0 player
.byte $11,$06,$17,$0F ; sp1 purple
.byte $11,$22,$22,$22 ; sp2 teal
.byte $11,$0C,$13,$22 ; sp3 marine
