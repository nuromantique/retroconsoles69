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
	.byte $32, $42, $10, $6D  ; B
	.byte $32, $51, $10, $77  ; O
	.byte $32, $41, $10, $81 ; A
	.byte $32, $54, $10, $8B ; T

	.byte $92, $70, $10, $64 ; P
	.byte $92, $72, $10, $6E ; R
	.byte $92, $45, $10, $78 ; E
	.byte $92, $73, $10, $82 ; S
	.byte $92, $73, $10, $8C ; S

	.byte $9C, $53, $10, $64 ; S
	.byte $9C, $54, $10, $6E ; T
	.byte $9C, $41, $10, $78 ; A
	.byte $9C, $52, $10, $82 ; R
	.byte $9C, $54, $10, $8C ; T


