#!/bin/bash

# Verizon SuperTicket Bot Runner Script
# This script runs the specialized Verizon SuperTicket automation bot

echo "🎫 Starting Verizon SuperTicket Bot..."
echo "Target: https://www.verizon.com/digital/nsa/secure/ui/vzup/#/superTicketDetails/"
echo ""

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo "❌ Error: Java is not installed or not in PATH"
    exit 1
fi

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "❌ Error: Maven is not installed or not in PATH"
    exit 1
fi

# Create necessary directories
mkdir -p screenshots
mkdir -p logs

# Check if Verizon config exists
if [ ! -f "verizon-config.properties" ]; then
    echo "⚠️  Warning: verizon-config.properties not found"
    echo "   Please copy verizon-config.properties.example and configure your settings"
    echo "   Or the bot will use default values"
    echo ""
fi

# Compile the project
echo "🔨 Compiling Verizon SuperTicket Bot..."
mvn clean compile -q

if [ $? -ne 0 ]; then
    echo "❌ Error: Compilation failed"
    exit 1
fi

echo "✅ Compilation successful"
echo ""

# Display configuration info
echo "📋 Bot Configuration:"
echo "   - Browser: Chrome (configurable)"
echo "   - Max Wait Time: 10 minutes"
echo "   - Claim Check Interval: 100ms"
echo "   - Screenshots: Enabled"
echo ""

# Run the Verizon SuperTicket bot
echo "🚀 Starting Verizon SuperTicket Bot..."
echo "   The bot will:"
echo "   1. Navigate to Verizon SuperTicket page"
echo "   2. Handle authentication if needed"
echo "   3. Monitor the countdown timer"
echo "   4. Rapidly click 'Try to Claim' when available"
echo "   5. Capture screenshots for debugging"
echo ""

mvn exec:java -Dexec.mainClass="com.verizon.bot.VerizonSuperTicketBot" -Dexec.args="$@"

echo ""
echo "🏁 Verizon SuperTicket Bot execution completed."
echo "📸 Check the screenshots/ directory for visual debugging"
echo "📝 Check the logs/ directory for detailed logs"
