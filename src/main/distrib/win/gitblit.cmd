@SETLOCAL

@SET gbhome=%~dp0
@SET gbhome=%gbhome:~0,-1%

@SET "JAVA_EXE=java.exe"
@IF DEFINED JAVA_HOME SET "JAVA_EXE=%JAVA_HOME%\bin\java.exe"

@"%JAVA_EXE%" --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.net=ALL-UNNAMED -cp "%gbhome%\gitblit.jar;%gbhome%\ext\*" com.gitblit.GitBlitServer --baseFolder "%gbhome%\data" %*

@ENDLOCAL
