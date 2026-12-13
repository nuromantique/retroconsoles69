.import famistudio_init
.import famistudio_music_play
.import famistudio_music_stop
.import famistudio_music_pause
.import famistudio_sfx_init
.import famistudio_sfx_play

.include "Songs.s"
.include "SoundEffects.s"

.export audio_init
.proc audio_init
	; load music data address from "mygame_music.s"
	LDX #.lobyte(music_data_nesboats)
	LDY #.hibyte(music_data_nesboats)

	; non-zero for NTSC
	LDA #1

	; initialize music engine
	JSR famistudio_init


	ldx #.lobyte(sounds)
	ldy #.hibyte(sounds)

	jsr famistudio_sfx_init

	RTS
.endproc

.export audio_game_screen
.proc audio_game_screen
	JSR famistudio_music_stop
	LDA #0
	JSR famistudio_music_play
	RTS
.endproc

.export audio_death_screen
.proc audio_death_screen
	jsr famistudio_music_stop
	lda #1
	jsr famistudio_music_play
	rts
.endproc

.export audio_boat_damaged
.proc audio_boat_damaged
	lda #0
	ldx #0
	jsr famistudio_sfx_play
	rts
.endproc

.export audio_box_breaking
.proc audio_box_breaking
	lda #1
	ldx #30
	jsr famistudio_sfx_play
	rts
.endproc

.export audio_shooting_player
.proc audio_shooting_player
	lda #2
	ldx #0
	jsr famistudio_sfx_play
	rts
.endproc

.export audio_shooting_enemy
.proc audio_shooting_enemy
	lda #2
	ldx #15
	jsr famistudio_sfx_play
	rts
.endproc

.export audio_stop
.proc audio_stop
	jsr famistudio_music_stop
	rts
.endproc