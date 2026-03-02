#!/bin/bash

echo "🚀 Stock Analyzer Web Application Launcher"
echo "=========================================="

# Check if Maven is available
if command -v mvn &> /dev/null; then
    echo "✅ Maven found - starting web application..."
    echo "📍 Access the app at: http://localhost:8080"
    echo "🔄 Starting Spring Boot application..."
    mvn spring-boot:run
elif command -v brew &> /dev/null; then
    echo "⚠️  Maven not found, but Homebrew is available"
    echo "🔧 Installing Maven via Homebrew..."
    brew install maven
    echo "✅ Maven installed - starting web application..."
    echo "📍 Access the app at: http://localhost:8080"
    mvn spring-boot:run
else
    echo "❌ Neither Maven nor Homebrew found"
    echo ""
    echo "🔧 Please install Maven to run the web application:"
    echo ""
    echo "Option 1 - Install Homebrew first, then Maven:"
    echo '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    echo "brew install maven"
    echo ""
    echo "Option 2 - Use an IDE like IntelliJ IDEA or Eclipse:"
    echo "- Import the webapp folder as a Maven project"
    echo "- Run WebApplication.java"
    echo "- Access at http://localhost:8080"
    echo ""
    echo "Option 3 - Manual Maven installation:"
    echo "- Download Maven from https://maven.apache.org/download.cgi"
    echo "- Extract and add to PATH"
    echo "- Run: mvn spring-boot:run"
    echo ""
    echo "📖 See RUN_WEBAPP.md for detailed instructions"
fi
