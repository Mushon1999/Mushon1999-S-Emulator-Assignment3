#!/bin/bash

# Change to script directory
cd "$(dirname "$0")"

echo "Starting S-Emulator Client..."

# Check if Java is available
if ! java -version >/dev/null 2>&1; then
    echo "Error: Java is not installed or not in PATH"
    echo "Please install Java 17 or later"
    exit 1
fi

# Set JavaFX path
JAVAFX_PATH="../javafx-sdk-21.0.2/lib"

# Check if JavaFX is available
if [ -f "$JAVAFX_PATH/javafx.controls.jar" ]; then
    echo "Using JavaFX from: $JAVAFX_PATH"
    java --module-path "$JAVAFX_PATH" --add-modules javafx.controls,javafx.fxml -cp "s-emulator-client.jar:lib/*" se.emulator.client.SEMulatorClientApp
else
    echo "JavaFX not found at $JAVAFX_PATH"
    echo "Trying to run without JavaFX module path..."
    java -cp "s-emulator-client.jar:lib/*" se.emulator.client.SEMulatorClientApp
fi

