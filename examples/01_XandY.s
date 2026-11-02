.export Main

.segment "CODE"

.proc Main

 ; load some values into some registers
  ldx #5
  ldy #5
  lda #2

  ; increment the value of X
  inx

  ; decrement the value of X,
  dex

  ; decrement the value Y
  dey

  ; increment the value of Y
  iny

 ; ldx #$43 ; loads hexadecimal 43 into register X, which is decimal 67

  ; store the values of A, X, and Y into memory (see in debugger RAM panel)
  sta $02
  stx $03
  sty $04

  tax ;move the value of A into X, X should be 2
  tay ;move the value of A into Y, Y should be 2
  ; all registers should hold 2

  ldx #15 ; load 15 into register X
  
  txa ;move the value of X into A, A should be 15
  tay ;move the value of A into Y, Y should be 15
  ;all registers should hold 15

  ldy #8
  tya ;move the value of Y into A, A should be 8
  ;all registers should hold 8

  txs ;move the value of X into the stack pointer, SP should be 8
  ldx #77
  tsx ;move the value of SP into X

  lda #3 ; load 3 into A register

  php ; push the processor flag status onto the stack, can be used to later restore cpu state
  ; NOTE:: if other bullshit gets pushed onto the stack, plp will not work as intended, so need to pull off the bullshit first
  
  ; so for instance, i throw smth random onto the stack::
  pha ; push 3 onto the stack
  ; which i now have to pop back onto A with pla before i call plp
  pla

  plp ; give me my flags back from when i called php

  ; MATHS INNIT
  clc ; clear the carry flag
  lda #4 ; throw decimal 4 into A
  adc #5 ; add 5 to A, A should now be 9

  sec ; SET carry flag before subtracting, only clc for addition
  ; note that A is now 9
  sbc #3 ; subtract 3 from A, A should now be 6

  cmp #6 ; compare A to 6, should set the zero flag since A is 6
  cmp #8 ; compare A to 8, should not set the zero flag since A is 6, not 8
  ; saves doing a subtract ig

  ldy #10 
  ldx #6

  cpy #10 ; compare Y to 10, should set the zero flag since Y is 10
  cpx #10 ; compare X to 10, should not set the zero flag since X is 6, not 10

  ; LOGIC GATES
  lda #4;
  and #3 ; A will now be 0 because 4 AND 3 is 0
  lda #4
  ora #3
  lda #4
  eor #3 ; XOR

  lda #16

COUNTER = $80 ; this is fun
sta COUNTER ; store 16 into memory location $80

  inc COUNTER
  inc COUNTER
  dec COUNTER

  lda COUNTER
  ; A should now be 17

  asl ; arithmetic shift left, A should now be 34 // double
  lsr ; logical shift right, A should now be 17 // halve
  clc ; i think clearing it makes sense here????
  rol 
  clc
  ror

  lda #1
  cmp #2
  bne TargetBNE
  lda #3 ; skipped

TargetBNE:
  lda #4 

  cmp #4
  beq TargetBEQ
  lda #5 ; skipped

TargetBEQ:
  lda #6

  sec
  bcs TargetBCS
  lda #7 ; skipped

TargetBCS:
  lda #8

  clc
  bcc TargetBCC
  lda #9 ; skipped

TargetBCC:
  lda #10

  clv
  bvc TargetBVC
  lda #11 ; skipped

TargetBVC:
  lda #1

NEW_COUNTER = $90
  sta NEW_COUNTER
  dec NEW_COUNTER
  dec NEW_COUNTER ;new counter should now be -1
  lda NEW_COUNTER

  bmi TargetBMI
  lda #12 ; skipped

TargetBMI:
  lda #13

bpl TargetBPL
  lda #14 ; skipped

TargetBPL:
  lda #15

  clv
  lda #$7F
  adc #$01 ; A should now be $80, which is negative

  bvs TargetBVS
  lda #16 ; skipped

TargetBVS:
  lda #17

  cld
  sed
  cli
  sei

  nop

  brk

  rts
.endproc
