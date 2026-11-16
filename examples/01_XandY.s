.export Main

.segment "CODE"



.proc Main

 ; load some values into some registers
  ldx #5
  ldy #5
  lda #2

  rts
.endproc
