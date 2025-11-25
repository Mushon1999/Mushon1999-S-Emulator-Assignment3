@echo off
REM Build script for S-Emulator Client (Windows)

REM Change to script directory
cd /d "%~dp0"

echo Building S-Emulator Client...

REM Create build directories
if not exist build\classes mkdir build\classes
if not exist build\lib mkdir build\lib

REM Copy JAR files to lib directory
copy lib\gson-2.10.1.jar build\lib\ >nul

REM Set JavaFX path to bundled SDK
set JAVAFX_PATH=..\javafx-sdk-21.0.2\lib

REM Compile client classes
echo Compiling client classes...
javac --module-path "%JAVAFX_PATH%" --add-modules javafx.controls,javafx.fxml -cp "build\lib\*" -d build\classes ^
    src\main\java\se\emulator\server\User.java ^
    src\main\java\se\emulator\server\ProgramInfo.java ^
    src\main\java\se\emulator\server\FunctionInfo.java ^
    src\main\java\se\emulator\server\ExecutionHistory.java ^
    src\main\java\se\emulator\server\ChatMessage.java ^
    src\main\java\se\emulator\server\ExecutionResult.java ^
    src\main\java\se\emulator\console\ThemeManager.java ^
    src\main\java\se\emulator\client\*.java

if %errorlevel% neq 0 (
    echo Compilation failed!
    pause
    exit /b 1
)

REM Copy resources (CSS files) into build\classes
echo Copying CSS resources...
if not exist build\classes\se\emulator\console mkdir build\classes\se\emulator\console
copy src\main\resources\se\emulator\console\*.css build\classes\se\emulator\console\ >nul 2>&1

REM Create JAR file
echo Creating JAR file...
cd build
jar -cfm ..\s-emulator-client.jar ..\MANIFEST.MF -C classes .

cd ..
echo Client build complete! JAR file: s-emulator-client.jar
pause

