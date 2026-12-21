@echo off
rem Starts Elden Ring through me3 with Nomad's Burden loaded, on a save file
rem of its own. me3 keeps the game offline unless you tell it otherwise.
me3 launch --game eldenring --profile "%~dp0nomads-burden.me3" --savefile NomadsBurden.sl2
if errorlevel 1 pause
