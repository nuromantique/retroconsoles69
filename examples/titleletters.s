; letters for title and win/loss screens

; same as OAM stuff - could maybe put other sprites in here for cleanup if time permits??
; byte 0 - Y 
; byte 1 - tile
; byte 2 - attributes
; byte 3 - X
; position coordinates are recorded in hexadecimal

initial_palette:
	.byte $1F,$21,$33,$30

hello: ; title screen text
	.byte $32, $42, $00, $6D  ; B
	.byte $32, $51, $00, $77  ; O
	.byte $32, $41, $00, $81 ; A
	.byte $32, $54, $00, $8B ; T

	.byte $92, $70, $00, $64 ; P
	.byte $92, $72, $00, $6E ; R
	.byte $92, $45, $00, $78 ; E
	.byte $92, $73, $00, $82 ; S
	.byte $92, $73, $00, $8C ; S

	.byte $9C, $53, $00, $64 ; S
	.byte $9C, $54, $00, $6E ; T
	.byte $9C, $41, $00, $78 ; A
	.byte $9C, $52, $00, $82 ; R
	.byte $9C, $54, $00, $8C ; T


