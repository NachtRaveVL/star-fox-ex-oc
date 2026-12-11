@echo off
pushd "%~dp0" || exit /b 1
dosbox-x -c "mount c ." -c "c:" ^
    -c "path Z:\;C:\BIN" -c "set sasmheap=14400" -c "cd sfes" ^
    -c "make clean" -c "make hardware=1 newface=1 msu1=0" ^
    -c "if not errorlevel 1 copy /y sfes.sfc ..\sfes_hw.sfc" ^
    -c "make clean" -c "exit"
popd
