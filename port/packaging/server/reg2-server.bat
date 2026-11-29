@echo off
rem Starts the dedicated server with the settings below. Options given to this file go after them, and win.
set PORT=27920
set MAPS=downtown-6p,industrial-6p,res-6p,mp1-6p,mp2-6p,mp5-6p
set PLAYERS=6
rem Any other options, for example: set OPTIONS=--gametype 2 --timelimit 10 --police
set OPTIONS=

rem This folder, without the backslash at its end
set HERE=%~dp0
set HERE=%HERE:~0,-1%
"%HERE%\reg2-server.exe" --server --data "%HERE%" --port %PORT% --maps %MAPS% --players %PLAYERS% %OPTIONS% %*
rem Keeps the window open after an error, to read it
if errorlevel 1 pause
