@ECHO OFF
TITLE = FIA_Tree Volume and Biomass Compiler

SET SHOWWINDOW=%1
SET SHOWMSG=%2

IF EXIST "%APPDATA%"\FIABiosum\tvbc_error_msg.txt DEL "%APPDATA%"\FIABiosum\tvbc_error_msg.txt

REM if you want to send standard out to the screen, set the SHOWWINDOW variable from the calling function to "Y"
IF "%SHOWWINDOW%"=="N" (set "SUFFIX=> "%APPDATA%"\FIABiosum\tvbc_error_msg.txt 2>&1")

IF NOT EXIST "%JAVA_HOME%"\bin\JAVA.EXE GOTO tryagain

REM Update the tryagain section if the arguments change
CALL "%JAVA_HOME%"\bin\JAVA.EXE -jar "%APPDATA%"/FIABiosum/FIA_TreeVBC.jar -i "%APPDATA%"/FIABiosum/tvbc_tree_data.db -it tvbc_tree_data ^
-o "%APPDATA%"/FIABiosum/tvbc_tree_data.db -ot tvbc_tree_data_calc %SUFFIX%

SET ERRNUM=%ERRORLEVEL%

IF "%ERRNUM%"=="1" GOTO tryagain
IF "%ERRNUM%"=="-1" GOTO errdb
IF "%ERRNUM%"=="-2" GOTO errtree
IF "%ERRNUM%"=="0" GOTO success

:tryagain
CALL JAVA.EXE -jar  "%APPDATA%"/FIABiosum/FIA_TreeVBC.jar -i "%APPDATA%"/FIABiosum/tvbc_tree_data.db -it tvbc_tree_data ^
-o "%APPDATA%"/FIABiosum/tvbc_tree_data.db -ot tvbc_tree_data_calc %SUFFIX%
SET ERRNUM=%ERRORLEVEL%

IF "%ERRNUM%"=="1" GOTO errjava
IF "%ERRNUM%"=="-1" GOTO errdb
IF "%ERRNUM%"=="-2" GOTO errtree
IF "%ERRNUM%"=="0" GOTO success

GOTO errunk

:errdb
echo msgbox "SQLite database file not found",0,"FIA-TVBC Volume and Biomass Compiler" > %tmp%\biosum_err_msg.vbs
IF "%SHOWMSG%"=="Y" wscript %tmp%\biosum_err_msg.vbs
del %tmp%\biosum_err_msg.vbs
GOTO exit

:errtree
echo msgbox "Not a valid tree count",0,"FIA-TVBC Volume and Biomass Compiler" > %tmp%\biosum_err_msg.vbs
IF "%SHOWMSG%"=="Y" wscript %tmp%\biosum_err_msg.vbs
del %tmp%\biosum_err_msg.vbs
GOTO exit

:errjava
Rem This section requires a specific version/location for the JDK
echo msgbox "Problem detected running JAVA.EXE" + CHR(13) + "64-bit requirements" + CHR(13) + "-----------------------" + CHR(13) + "Install Java 8" + CHR(13) + "Install JDK1.8 (optional)",0,"FICS Volume and Biomass Compiler" > %tmp%\biosum_err_msg.vbs
IF "%SHOWMSG%"=="Y" wscript %tmp%\biosum_err_msg.vbs
del %tmp%\biosum_err_msg.vbs
echo Problem detected running JAVA.EXE\r\n64-bit requirements\r\n-----------------------\r\nInstall JDK1.8 (optional)>>"%APPDATA%"\FIABiosum\tvbc_error_msg.txt
GOTO exit

:errunk
SET /P ERRMSG=<"%APPDATA%"/FIABiosum/TVBC_ERROR_MSG.TXT
echo msgbox "%ERRMSG%",0,"FIA-TVBC Volume and Biomass Compiler" > %tmp%\biosum_err_msg.vbs
IF "%SHOWMSG%"=="Y" wscript %tmp%\biosum_err_msg.vbs
del %tmp%\biosum_err_msg.vbs
GOTO exit

:success
echo msgbox "Done with with no errors detected",0,"FICS Volume and Biomass Compiler" > %tmp%\biosum_msg.vbs
IF "%SHOWMSG%"=="Y" wscript %tmp%\biosum_msg.vbs
del %tmp%\biosum_msg.vbs

:exit
IF "%SHOWMSG%"=="" EXIT
IF "%SHOWMSG%"=="N" EXIT
IF "%SHOWMSG%"=="Y" EXIT
