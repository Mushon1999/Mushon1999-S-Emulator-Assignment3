@echo off
REM Build script for S-Emulator Server (Windows)

REM Change to script directory
cd /d "%~dp0"

echo Building S-Emulator Server...

REM Create build directories
if not exist build\classes mkdir build\classes
if not exist build\lib mkdir build\lib

REM Copy JARs to lib directory
copy lib\gson-2.10.1.jar build\lib\ >nul
copy lib\servlet-api-4.0.1.jar build\lib\ >nul

REM Compile server classes
echo Compiling server classes...
javac -cp "build\lib\*" -d build\classes ^
    src\main\java\se\emulator\engine\*.java ^
    src\main\java\se\emulator\server\*.java

if %errorlevel% neq 0 (
    echo Compilation failed!
    pause
    exit /b 1
)

REM Create WAR file structure
echo Creating WAR file...
if not exist build\war\WEB-INF\classes mkdir build\war\WEB-INF\classes
if not exist build\war\WEB-INF\lib mkdir build\war\WEB-INF\lib

REM Copy classes to WEB-INF\classes
xcopy /s /y build\classes\* build\war\WEB-INF\classes\ >nul

REM Copy libraries to WEB-INF\lib
copy build\lib\gson-2.10.1.jar build\war\WEB-INF\lib\ >nul

REM Copy web.xml
copy src\main\webapp\WEB-INF\web.xml build\war\WEB-INF\ >nul

REM Create WAR
cd build\war
jar -cf ..\..\s-emulator-server.war .

cd ..\..
echo Server build complete! WAR file: s-emulator-server.war
pause

