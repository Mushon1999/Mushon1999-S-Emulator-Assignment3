#!/bin/bash

# =============================================================================
# S-Emulator Windows Submission Package Creator
# =============================================================================
# Creates a ready-to-run Windows package with all dependencies
#
# PREREQUISITE: Download Windows JavaFX SDK 21.0.2 from https://gluonhq.com/products/javafx/
# and extract it to: javafx-sdk-21.0.2-windows/
# =============================================================================

set -e  # Exit on error

# Change to script directory
cd "$(dirname "$0")"

echo "=============================================="
echo "S-Emulator Windows Submission Package Creator"
echo "=============================================="
echo ""

# -----------------------------------------------------------------------------
# Step 1: Check for Windows JavaFX SDK
# -----------------------------------------------------------------------------
WINDOWS_JAVAFX="javafx-sdk-21.0.2-windows"

if [ ! -d "$WINDOWS_JAVAFX" ]; then
    echo "ERROR: Windows JavaFX SDK not found!"
    echo ""
    echo "Please download the Windows JavaFX SDK 21.0.2 from:"
    echo "  https://gluonhq.com/products/javafx/"
    echo ""
    echo "Extract it to: $(pwd)/$WINDOWS_JAVAFX/"
    echo ""
    echo "The folder should contain:"
    echo "  $WINDOWS_JAVAFX/lib/*.jar"
    echo "  $WINDOWS_JAVAFX/lib/*.dll"
    exit 1
fi

if [ ! -f "$WINDOWS_JAVAFX/lib/javafx.controls.jar" ]; then
    echo "ERROR: Windows JavaFX SDK appears incomplete!"
    echo "Missing: $WINDOWS_JAVAFX/lib/javafx.controls.jar"
    exit 1
fi

echo "[OK] Windows JavaFX SDK found at $WINDOWS_JAVAFX/"

# -----------------------------------------------------------------------------
# Step 2: Build server and client
# -----------------------------------------------------------------------------
echo ""
echo "Building server..."
cd s-emulator-server
./build.sh
cd ..

echo ""
echo "Building client..."
cd s-emulator-client
./build.sh
cd ..

# -----------------------------------------------------------------------------
# Step 3: Create submission folder structure (flat layout)
# -----------------------------------------------------------------------------
SUBMISSION_DIR="s-emulator-submission"

echo ""
echo "Creating submission folder structure..."

# Clean previous submission
rm -rf "$SUBMISSION_DIR"
rm -f "${SUBMISSION_DIR}.zip"

# Create directories (flat structure for easy access)
mkdir -p "$SUBMISSION_DIR/javafx-sdk-21.0.2/lib"
mkdir -p "$SUBMISSION_DIR/lib"

# -----------------------------------------------------------------------------
# Step 4: Copy Windows JavaFX SDK (JAR + DLL files only)
# -----------------------------------------------------------------------------
echo "Copying Windows JavaFX SDK..."
cp "$WINDOWS_JAVAFX/lib/"*.jar "$SUBMISSION_DIR/javafx-sdk-21.0.2/lib/"
cp "$WINDOWS_JAVAFX/lib/"*.dll "$SUBMISSION_DIR/javafx-sdk-21.0.2/lib/" 2>/dev/null || true

# Also copy javafx.properties if it exists
cp "$WINDOWS_JAVAFX/lib/javafx.properties" "$SUBMISSION_DIR/javafx-sdk-21.0.2/lib/" 2>/dev/null || true

# -----------------------------------------------------------------------------
# Step 5: Copy built artifacts to root level
# -----------------------------------------------------------------------------
echo "Copying server files..."
cp s-emulator-server/s-emulator-server.war "$SUBMISSION_DIR/"

echo "Copying client files..."
cp s-emulator-client/s-emulator-client.jar "$SUBMISSION_DIR/"
cp s-emulator-client/lib/gson-2.10.1.jar "$SUBMISSION_DIR/lib/"

# -----------------------------------------------------------------------------
# Step 6: Create run-client.bat with correct paths and CRLF line endings
# -----------------------------------------------------------------------------
echo "Creating run-client.bat with Windows line endings..."

# Create the bat file content with paths adjusted for flat structure
# Using printf with \r\n for Windows CRLF line endings
printf '@echo off\r\n' > "$SUBMISSION_DIR/run-client.bat"
printf 'echo Starting S-Emulator Client...\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'REM Change to script directory\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'cd /d "%%~dp0"\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'REM Check if Java is available\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'java -version >nul 2>&1\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'if %%errorlevel%% neq 0 (\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    echo Error: Java is not installed or not in PATH\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    echo Please install Java 17 or later\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    pause\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    exit /b 1\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf ')\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'REM Set JavaFX path (same directory level)\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'set JAVAFX_PATH=javafx-sdk-21.0.2\\lib\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'REM Check if JavaFX is available\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'if exist "%%JAVAFX_PATH%%\\javafx.controls.jar" (\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    echo Using JavaFX from: %%JAVAFX_PATH%%\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    java --module-path "%%JAVAFX_PATH%%" --add-modules javafx.controls,javafx.fxml -cp "s-emulator-client.jar;lib\\*" se.emulator.client.SEMulatorClientApp\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf ') else (\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    echo JavaFX not found at %%JAVAFX_PATH%%\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    echo Please ensure javafx-sdk-21.0.2 folder exists\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    pause\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '    exit /b 1\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf ')\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf '\r\n' >> "$SUBMISSION_DIR/run-client.bat"
printf 'pause\r\n' >> "$SUBMISSION_DIR/run-client.bat"

# -----------------------------------------------------------------------------
# Step 7: Create README.txt with Windows instructions
# -----------------------------------------------------------------------------
echo "Creating README.txt..."

# Create README with CRLF line endings
printf '================================================================================\r\n' > "$SUBMISSION_DIR/README.txt"
printf 'S-EMULATOR CLIENT-SERVER SYSTEM - WINDOWS SETUP GUIDE\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '================================================================================\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 'PREREQUISITES\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '-------------\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '1. Java 17 or later installed\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Download from: https://adoptium.net/\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Verify with: java -version\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '2. Apache Tomcat 9 or later\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Download from: https://tomcat.apache.org/download-90.cgi\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Extract to a folder (e.g., C:\\tomcat)\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 'STEP 1: DEPLOY THE SERVER\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '-------------------------\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '1. Copy s-emulator-server.war to Tomcat'\''s webapps folder:\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Example: C:\\tomcat\\webapps\\s-emulator-server.war\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '2. Start Tomcat:\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Run: C:\\tomcat\\bin\\startup.bat\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '3. Wait 5-10 seconds for deployment\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '4. Verify server is running by opening in browser:\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   http://localhost:8080/s-emulator-server/api/users\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '   - Should show: [{"username":"admin","credits":1000,...}]\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 'STEP 2: RUN THE CLIENT\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '----------------------\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '1. Double-click: run-client.bat\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '2. The S-Emulator client window should open\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '3. Login with any username (new users start with 1000 credits)\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 'TROUBLESHOOTING\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '---------------\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '- "Java is not recognized": Add Java to your PATH environment variable\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '- Client can'\''t connect: Make sure Tomcat is running and server is deployed\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '- JavaFX errors: The JavaFX SDK is included in javafx-sdk-21.0.2 folder\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 'FOLDER STRUCTURE\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '----------------\r\n' >> "$SUBMISSION_DIR/README.txt"
printf 's-emulator-submission/\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  javafx-sdk-21.0.2/     <- JavaFX libraries (DO NOT MODIFY)\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '    lib/\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  lib/                   <- Client dependencies\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  s-emulator-client.jar  <- Client application\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  s-emulator-server.war  <- Server application\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  run-client.bat         <- Double-click to run client\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '  README.txt             <- This file\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '\r\n' >> "$SUBMISSION_DIR/README.txt"
printf '================================================================================\r\n' >> "$SUBMISSION_DIR/README.txt"

# -----------------------------------------------------------------------------
# Step 8: Create ZIP file
# -----------------------------------------------------------------------------
echo "Creating ZIP file..."
zip -r "${SUBMISSION_DIR}.zip" "$SUBMISSION_DIR"

# -----------------------------------------------------------------------------
# Done!
# -----------------------------------------------------------------------------
echo ""
echo "=============================================="
echo "SUCCESS! Submission package created!"
echo "=============================================="
echo ""
echo "Folder: $SUBMISSION_DIR/"
echo "ZIP:    ${SUBMISSION_DIR}.zip"
echo ""
echo "Contents:"
ls -la "$SUBMISSION_DIR/"
echo ""
echo "To run on Windows:"
echo "  1. Extract the ZIP on a Windows machine"
echo "  2. Deploy s-emulator-server.war to Tomcat"
echo "  3. Double-click run-client.bat"
echo ""
