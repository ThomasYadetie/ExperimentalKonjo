#!/bin/bash

# Ticketing Bot Runner Script
# This script compiles and runs the ticketing automation bot

echo "Starting Ticketing Automation Bot..."

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo "Error: Java is not installed or not in PATH"
    exit 1
fi

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "Error: Maven is not installed or not in PATH"
    exit 1
fi

# Create screenshots directory if it doesn't exist
mkdir -p screenshots

# Compile the project
echo "Compiling project..."
mvn clean compile

if [ $? -ne 0 ]; then
    echo "Error: Compilation failed"
    exit 1
fi

# Run the bot
echo "Running Ticketing Bot..."
mvn exec:java -Dexec.mainClass="com.verizon.bot.TicketingBot" -Dexec.args="$@"

echo "Ticketing Bot execution completed."
