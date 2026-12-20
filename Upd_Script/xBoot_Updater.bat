@echo off
cls
title CCBoot Server 20191221 Updater v1.0.8 - By bdstd@2026

set xpath=%cd%
set xurl=https://raw.githubusercontent.com/bdstd/win/main
set xurl_path=xBoot

:check
call :check_unblock "%~0"
call :check_uac
call :check_license
call :check_crt
call :prepare_mklnk
call :prepare_xunrar

:update_info
set local_ver_path=Version.txt

set upd_ver=20261220.000
set upd_part=2
set upd_hash1=8b54178771995e5233840c293f121107fb96afc3
set upd_hash2=1e3edc478c9f04cf94e68dedd9e4d0a9b5c67a56

if exist .beta (
	set upd_ver=20261220.000.Beta
	set upd_part=2
	set upd_hash1=c8774b225e66722b839dd37c3142762beb3d76cb
	set upd_hash2=ec6de35b2bf540e6587887d9cfcb275d80d794d8
)

if exist .beta_20261219.000 (
	set upd_ver=20261219.000
	set upd_part=2
	set upd_hash1=44ab699357859c763e7118c0b61ce615538997aa
	set upd_hash2=62d049dc975cb4fddf47b777631d1f8153251833
)

if exist .beta_20261217.000 (
	set upd_ver=20261217.000
	set upd_part=2
	set upd_hash1=24fa697575470744a909b6fbdc21c611831b7cd1
	set upd_hash2=51c6c9ba13ba9c0ab2c9afc638903c17919af2b3
)

if exist .rollback_20261112.000 (
	set upd_ver=20261112.000
	set upd_part=2
	set upd_hash1=24f080f4fbbc4c1e3365ccc8396120743af2618e
	set upd_hash2=ab24860954ffa098ed6467624577cb6520bb4f2a
)

if exist .rollback_20260829.003 (
	set upd_ver=20260829.003
	set upd_hash=8432e9c44cf4f8d516fb3fd9336c5869f2cf13a6
	set upd_part=
)

REM Sample Update No Part
REM set upd_ver=20260908.000
REM set upd_hash=bfdba6b5965b8e1a6453ad7f9abfa19a9030779b

REM Sample Update With Part
REM set upd_part=2
REM set upd_hash1=aebfbf8e8690a081b8f05d263eef2d069f34b4bb
REM set upd_hash2=6914ecfc35a83a07c41d34272eb28db7912fc8d5

:update_version_check
cls
echo Updating CCBoot Server...
echo [+] Online Version = %upd_ver%
set cur_ver=0
if exist "%local_ver_path%" set /p cur_ver=<"%local_ver_path%" >nul
echo [+] Current Version = %cur_ver%
if %cur_ver%==%upd_ver% (
	echo [+] No Update Available!
	goto update_done
) else (
	del /q "%local_ver_path%" >nul 2>&1
)
if defined upd_part echo [+] Update Part = %upd_part% File^(s^)
goto update_begin

:update_begin
if defined upd_part goto update_with_part
goto update_no_part

:update_no_part
md _Temp_Download_ >nul 2>&1
call :download_and_verify "_Temp_Download_\Update_%upd_ver%.rar" "%upd_hash%" "%xurl%/%xurl_path%/Update_%upd_ver%.rar"
echo [+] Extracting...
%xunrar% "_Temp_Download_\Update_%upd_ver%.rar" "%xpath%"  >nul 2>&1 || call :progress_fail "Failed To Extract Update Files!"
goto update_applying

:update_with_part
md _Temp_Download_ >nul 2>&1
for /L %%N in (1,1,%upd_part%) do (
    call :download_and_verify "_Temp_Download_\Update_%upd_ver%.part%%N.rar" "%%upd_hash%%N%%" "%xurl%/%xurl_path%/Update_%upd_ver%.part%%N.rar"
)
echo [+] Extracting...
%xunrar% "_Temp_Download_\Update_%upd_ver%.part1.rar" "%xpath%" >nul 2>&1 || call :progress_fail "Failed To Extract Update Files!"
goto update_applying

:update_applying
rd /s /q "_Temp_Download_"

echo [+] Updating To %upd_ver%...

REM ========================== CCBoot Update Section
:ccboot_kill_process
taskkill /f /im CCBoot.exe >nul 2>&1
taskkill /f /im CCBootHelper.exe >nul 2>&1
taskkill /f /im ExtF.exe >nul 2>&1
 
:ccboot_default_config
if not exist CCBoot.ini copy /y _Temp_Custom_\CCBoot.ini CCBoot.ini >nul 2>&1
 
:ccboot_clean_up
del /s /q _Temp_Custom_ >nul 2>&1
rd /s /q _Temp_Custom_ >nul 2>&1
del /s /q _Temp_Fix_ >nul 2>&1
rd /s /q _Temp_Fix_ >nul 2>&1

REM Old File
rd /s /q "CCBootHelper\HTTP\Altiris" >nul 2>&1
rd /s /q "CCBootHelper\HTTP\winpe" >nul 2>&1
if exist "CCBootHelper\TFTP\newip.cfg" rd /s /q "CCBootHelper\TFTP" >nul 2>&1
rd /s /q "CCBootHelper\Tools" >nul 2>&1

REM Old File ExtF
rd /s /q "CCBootExtF\_CCBoot_Additional_Options_" >nul 2>&1
rd /s /q "CCBootExtF\_CCU_Additional_Options_" >nul 2>&1
rd /s /q "CCBootExtF\_iShareDisk_Additional_Options_" >nul 2>&1
rd /s /q "CCBootExtF\_Mounted_Image_Tools_" >nul 2>&1
rd /s /q "CCBootExtF\_Tools_" >nul 2>&1
del /q "CCBootExtF\CCU_Additional_Options.enc" >nul 2>&1
del /q "CCBootExtF\iShareDisk_Additional_Options.enc" >nul 2>&1
del /q "CCBootExtF\Changelog.txt" >nul 2>&1
del /q "CCBootExtF\z_Update.bat" >nul 2>&1
 
xcopy /c /e /y /f _Temp_Update_\*.* >nul 2>&1
del /s /q _Temp_Update_ >nul 2>&1
rd /s /q _Temp_Update_ >nul 2>&1
 
:ccboot_register_firewall
echo [+] Registering Firewall...
netsh advfirewall firewall delete rule name="CCBoot" >nul 2>&1
netsh advfirewall firewall delete rule name="CCBootHelper" >nul 2>&1
netsh advfirewall firewall add rule name="CCBoot" program="%cd%\CCBoot.exe" dir=in profile=any action=allow >nul 2>&1
netsh advfirewall firewall add rule name="CCBootHelper" program="%cd%\CCBootHelper\CCBootHelper.exe" dir=in profile=any action=allow >nul 2>&1
 
:ccboot_optimize_tcp_udp
echo [+] Optimizing TCP/UDP...
reg add "HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\Tcpip\Parameters" /v "TcpTimedWaitDelay" /t REG_DWORD /d "3" /f >nul 2>&1
netsh int ipv4 set dynamicport tcp start=1025 num=64511 >nul 2>&1
netsh int ipv6 set dynamicport tcp start=1025 num=64511 >nul 2>&1
netsh int ipv4 set dynamicport udp start=1025 num=64511 >nul 2>&1
netsh int ipv6 set dynamicport udp start=1025 num=64511 >nul 2>&1
 
:ccboot_begin
sc query CCBoot | find /i "ccboot" >nul || ( start "" _install_or_repair.bat & goto update_done )

:start_ccboot
net start CCBoot >nul 2>&1
if exist CCBootUI.exe (
	start "" CCBootUI.exe -mini
) else (
	start "" CCBoot.exe -mini
)
if exist CCBootUI_Set_Shortcut_And_Startup.bat (
	start CCBootUI_Set_Shortcut_And_Startup.bat
)
if exist ReadMe.txt start "" notepad.exe ReadMe.txt
if exist Changelog.txt start "" notepad.exe Changelog.txt

:clean_update_flag
del /q ".rollbac*" >nul 2>&1
REM del /q ".beta" >nul 2>&1
REM ========================== End Of CCBoot Update Section

goto update_done

:update_done
echo %upd_ver%>"%local_ver_path%"
echo [+] Done!
timeout /t 5 >nul
goto exit_script

:check_unblock
dir /r "%~1" | find /i "Zone.Identifier" >nul && (
    cls
    echo Please Unblock "z_Update.bat" In Its Properties
    pause>nul
    goto exit_script
)
exit /b

:check_uac
cls
echo Checking UAC...
fsutil dirty query %SystemDrive% >nul 2>&1 || (
	call :download_and_verify Disable_Full_UAC.reg f1e5d78780364a2ac06a215137051084fe7123fa https://raw.githubusercontent.com/bdstd/win/main/Disable_Full_UAC.reg
	cls
	echo Windows UAC Is Active!
	echo.
	echo Please Import "%cd%\Disable_Full_UAC.reg" And Reboot This PC!
	REM echo Please Set Or Run z_Update.bat As Administrator!
	pause>nul
	goto exit_script
)
exit /b

:check_license
cls
echo Checking License...
call :download_and_verify "License.exe" "bd0f31c3760ff95fb6d32181299c2986665f42b8" "%xurl%/Lic/License_v1.0.4.exe"
call :download_and_verify "License.bat" "84db19699bdcf83c0d9936bb9611eb2aa5664e8e" "%xurl%/Lic/License_v1.0.4.bat"
license.exe | find /i ": Registered" >nul && exit /b
cls
echo Starting Activation...
license.exe -b
license.exe | find /i ": Registered" >nul && exit /b
call :progress_fail "License Not Found In This PC!"

:check_crt
cls
echo Checking CRT...
call :download_and_verify "check_crt.exe" "dab81a8cd747a29849fdcc8c68887764d341f249" "%xurl%/Misc/check_crt.exe"
check_crt || call :progress_fail "Please Install Visual C++ Redistributable 2015 x64 or Higher First!"

:prepare_mklnk
cls
echo Updating MKLNK...
call :download_and_verify "mklnk.exe" "c63c5f75457870a675cf3660c15e56962aad5069" "%xurl%/Misc/mklnk.exe"
exit /b

:prepare_xunrar
del /q xUnRAR_v1.0.3.exe
set xunrar=xUnRAR.exe
cls
echo Updating xUnRAR...
call :download_and_verify "%xunrar%" "0aa8011492dad7b42c6ecbaac1329777e8525dd1" "%xurl%/xUnRAR_v1.0.3.exe"
exit /b

:download_and_verify
REM 1=file_path, 2=hash, 3=url
echo [+] Downloading "%~1"...
certutil -hashfile "%~1" | find /i "%~2">nul && echo     No Update! && exit /b
curl -s -L -H "Cache-Control: no-cache, no-store, must-revalidate" -o "%~1" "%~3"
certutil -hashfile "%~1" | find /i "%~2">nul && echo     Downloaded! || echo     SHA-1 Value Is Invalid, Please Try Again Later! && pause>nul && exit
exit /b

:progress_fail
cls
echo %~1
timeout /t 5 >nul
goto exit_script

:exit_script
exit
