#!/bin/bash

# Build script for S-Emulator Server
# Change to script directory
cd "$(dirname "$0")"

echo "Building S-Emulator Server..."

# Create build directory
mkdir -p build/classes
mkdir -p build/lib

# Copy JARs to lib directory
cp lib/gson-2.10.1.jar build/lib/
cp lib/servlet-api-4.0.1.jar build/lib/

# Compile server classes
echo "Compiling server classes..."
javac -cp "build/lib/*" -d build/classes \
    src/main/java/se/emulator/engine/*.java \
    src/main/java/se/emulator/server/*.java

if [ $? -ne 0 ]; then
    echo "Compilation failed!"
    exit 1
fi

# Create WAR file structure
echo "Creating WAR file..."
mkdir -p build/war/WEB-INF/classes
mkdir -p build/war/WEB-INF/lib

# Copy classes to WEB-INF/classes
cp -r build/classes/* build/war/WEB-INF/classes/

# Copy libraries to WEB-INF/lib
cp build/lib/gson-2.10.1.jar build/war/WEB-INF/lib/

# Copy web.xml
cp src/main/webapp/WEB-INF/web.xml build/war/WEB-INF/

# Create WAR
cd build/war
jar -cf ../../s-emulator-server.war .

cd ../..
echo "Server build complete! WAR file: s-emulator-server.war"
