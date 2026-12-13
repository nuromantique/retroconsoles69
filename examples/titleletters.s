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

	.byte $62, $0F, $00, $7A ; little boat

	.byte $92, $70, $00, $69 ; P
	.byte $92, $72, $00, $73 ; R
	.byte $92, $45, $00, $7D ; E
	.byte $92, $73, $00, $87 ; S
	.byte $92, $73, $00, $91 ; S

	.byte $9C, $53, $00, $69 ; S
	.byte $9C, $54, $00, $73 ; T
	.byte $9C, $41, $00, $7D ; A
	.byte $9C, $52, $00, $87 ; R
	.byte $9C, $54, $00, $91 ; T

gamewintext: ; win screen text
	.byte $32, $79, $00, $5F ; Y
	.byte $32, $4F, $00, $69 ; O
	.byte $32, $55, $00, $73 ; U

	.byte $32, $77, $00, $80 ; W
	.byte $32, $49, $00, $8A ; I
	.byte $32, $6E, $00, $92 ; N
	.byte $32, $21, $00, $9C ; !

	.byte $62, $53, $00, $48 ; S
	.byte $62, $43, $00, $52 ; C
	.byte $62, $4F, $00, $5C ; O
	.byte $62, $52, $00, $66 ; R
	.byte $62, $45, $00, $70 ; E

	.byte $92, $70, $00, $69 ; P
	.byte $92, $72, $00, $73 ; R
	.byte $92, $45, $00, $7D ; E
	.byte $92, $73, $00, $87 ; S
	.byte $92, $73, $00, $91 ; S

	.byte $9C, $53, $00, $69 ; S
	.byte $9C, $54, $00, $73 ; T
	.byte $9C, $41, $00, $7D ; A
	.byte $9C, $52, $00, $87 ; R
	.byte $9C, $54, $00, $91 ; T

gamelosetext: ; lose screen text
	.byte $32, $79, $00, $5F ; Y
	.byte $32, $4F, $00, $69 ; O
	.byte $32, $55, $00, $73 ; U
	
	.byte $32, $6C, $00, $80 ; L
	.byte $32, $4F, $00, $8A ; O
	.byte $32, $53, $00, $92 ; S
	.byte $32, $45, $00, $9C ; E

	.byte $62, $53, $00, $48 ; S
	.byte $62, $43, $00, $52 ; C
	.byte $62, $4F, $00, $5C ; O
	.byte $62, $52, $00, $66 ; R
	.byte $62, $45, $00, $70 ; E

	.byte $92, $70, $00, $69 ; P
	.byte $92, $72, $00, $73 ; R
	.byte $92, $45, $00, $7D ; E
	.byte $92, $73, $00, $87 ; S
	.byte $92, $73, $00, $91 ; S

	.byte $9C, $53, $00, $69 ; S
	.byte $9C, $54, $00, $73 ; T
	.byte $9C, $41, $00, $7D ; A
	.byte $9C, $52, $00, $87 ; R
	.byte $9C, $54, $00, $91 ; T





