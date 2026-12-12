.import famistudio_init
.import famistudio_music_play
.import famistudio_music_stop
.import famistudio_music_pause
.import famistudio_sfx_init
.import famistudio_sfx_play

.include "Shanty_v2.s"

.export audio_init
.proc audio_init
	; load music data address from "mygame_music.s"
	LDX #.lobyte(music_data_nesboats)
	LDY #.hibyte(music_data_nesboats)

	; non-zero for NTSC
	LDA #1

	; initialize music engine
	JSR famistudio_init

	RTS
.endproc

.export audio_game_screen
.proc audio_game_screen
	JSR famistudio_music_stop
	LDA #0
	JSR famistudio_music_play
	RTS
.endproc
