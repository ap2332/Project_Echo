@echo off
setlocal
cd /d "%~dp0"
if exist Project_Echo.pck goto run
copy /b pack.00+pack.01+pack.02 Project_Echo.pck.tmp || exit /b 1
move /y Project_Echo.pck.tmp Project_Echo.pck || exit /b 1
:run
Project_Echo.exe
