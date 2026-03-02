#!/bin/bash

# Stock Analyzer GUI Startup Script
echo "Starting Stock Analyzer GUI..."

# Check if Java is available
if ! command -v java &> /dev/null; then
    echo "Error: Java is not installed or not in PATH"
    exit 1
fi

# Check if the Java file exists
if [ ! -f "StockAnalyzerGUI.class" ]; then
    echo "Compiling StockAnalyzerGUI.java..."
    javac StockAnalyzerGUI.java
    if [ $? -ne 0 ]; then
        echo "Error: Failed to compile StockAnalyzerGUI.java"
        exit 1
    fi
fi

# Run the application
echo "Launching Stock Analyzer GUI..."
java StockAnalyzerGUI

echo "Stock Analyzer GUI has been closed."
