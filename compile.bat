@del 01_testing6502.o
@del 01_testing6502.nes
@del 01_testing6502.map.txt
@del 01_testing6502.labels.txt
@del 01_testing6502.nes.ram.nl
@del 01_testing6502.nes.0.nl
@del 01_testing6502.nes.1.nl
@del 01_testing6502.nes.dbg
@echo.
@echo Compiling...
"C:\Users\gmapc\cc65\bin\ca65" 01_testing6502.s -g -o 01_testing6502.o
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Linking...
"C:\Users\gmapc\cc65\bin\ld65" -o 01_testing6502.nes -C 01_testing6502.cfg 01_testing6502.o -m 01_testing6502.map.txt
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Success!
@GOTO endbuild
:failure
@echo.
@echo Build error!
:endbuild