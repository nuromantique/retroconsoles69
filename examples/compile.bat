@del famistudio_ca65.o
@del audioManager.o
@del 01_XandY.o
@del macros.o
@del neslibs.o
@del titleletters.o
@del 01_XandY.nes
@del 01_XandY.map.txt
@del 01_XandY.labels.txt
@del 01_XandY.nes.ram.nl
@del 01_XandY.nes.0.nl
@del 01_XandY.nes.1.nl
@del 01_XandY.nes.dbg
@echo.
@echo Compiling...
"C:\cc65\bin\ca65" 01_XandY.s -g -o 01_XandY.o
"C:\cc65\bin\ca65" macros.s -g -o macros.o
"C:\cc65\bin\ca65" neslib.s -g -o neslib.o
"C:\cc65\bin\ca65" titleletters.s -g -o titleletters.o
"C:\cc65\bin\ca65" famistudio_ca65.s -g -o famistudio_ca65.o
"C:\cc65\bin\ca65" audioManager.s -g -o audioManager.o
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Linking...
"C:\cc65\bin\ld65" -o 01_XandY.nes -C 01_XandY.cfg 01_XandY.o macros.o neslib.o famistudio_ca65.o audioManager.o  -m 01_XandY.map.txt
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Success!
01_XandY.nes
@GOTO endbuild
:failure
@echo.
@echo Build error!
:endbuild