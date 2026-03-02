# 📈 Stock Analyzer GUI

A modern desktop application for real-time stock analysis and market monitoring. Built with Java Swing, this application provides a comprehensive interface for analyzing stock sentiment, tracking top gainers, and monitoring the biggest market movers.

## 🚀 Features

### 📊 Stock Analysis Tab
- **Individual Stock Analysis**: Analyze specific stocks by entering a symbol
- **Website Content Analysis**: Scrape and analyze financial websites for stock sentiment
- **Confidence Scoring**: Multi-factor analysis with reliability scores
- **Recommendations**: AI-powered buy/sell/hold recommendations

### 🚀 Top Gainers Tab
- **Real-time Data**: Fetch live data from major financial websites
- **Multiple Sources**: Yahoo Finance, MarketWatch, CNBC, Bloomberg, Reuters
- **Top 10 Gainers**: Display stocks with highest positive percentage changes
- **Detailed Information**: Price, percentage change, volume, and company details

### 📈 Biggest Changes Tab (NEW!)
- **Comprehensive View**: Shows both top gainers and top losers
- **Market Volatility**: Track the biggest movers in both directions
- **Enhanced Sources**: Includes most active stocks and trending stocks
- **Dual Analysis**: Separate sections for gainers and losers with statistics

## 🛠️ Technical Features

### Data Processing
- **Web Scraping**: Advanced HTML parsing and content extraction
- **PDF Conversion**: Alternative data processing when external tools unavailable
- **Pattern Matching**: Intelligent stock data extraction from various formats
- **Error Handling**: Robust fallback mechanisms and network error recovery

### User Interface
- **Modern Design**: Clean, professional interface with intuitive navigation
- **Progress Indicators**: Real-time progress bars and status updates
- **Responsive Layout**: Adapts to different screen sizes
- **System Integration**: Native look and feel for your operating system

### Performance
- **Background Processing**: Non-blocking UI with SwingWorker threads
- **Memory Management**: Automatic cleanup of temporary files
- **Network Optimization**: Configurable timeouts and connection pooling
- **Resource Efficiency**: Minimal memory footprint and CPU usage

## 📋 Requirements

### System Requirements
- **Java**: Version 8 or higher (JDK 17 recommended)
- **Memory**: Minimum 512MB RAM (1GB recommended)
- **Storage**: 50MB free disk space
- **Network**: Internet connection for real-time data

### Optional Dependencies
- **wkhtmltopdf**: For enhanced PDF conversion (automatically detected)
- **Graphics**: Support for modern UI rendering

## 🚀 Quick Start

### Method 1: Using the Startup Script (Recommended)
```bash
cd webapp
./start.sh
```

### Method 2: Manual Compilation and Execution
```bash
cd webapp
javac StockAnalyzerGUI.java
java StockAnalyzerGUI
```

### Method 3: From Project Root
```bash
cd webapp && java StockAnalyzerGUI
```

## 📖 Usage Guide

### Getting Started
1. **Launch the Application**: Run the startup script or compile and execute manually
2. **Choose Your Analysis**: Select from three main tabs based on your needs
3. **Configure Data Sources**: Select from predefined sources or enter custom URLs
4. **Fetch Data**: Click the refresh button to get the latest market information
5. **Analyze Results**: Review the comprehensive analysis and recommendations

### Stock Analysis Tab
1. Enter a website URL containing stock information
2. Optionally enter a specific stock symbol
3. Click "🔍 Analyze Stock" to perform sentiment analysis
4. Review confidence scores and recommendations

### Top Gainers Tab
1. Select a data source from the dropdown menu
2. Click "🔄 Refresh Top Gainers" to fetch data
3. View the top 10 stocks with highest gains
4. Analyze volume, price changes, and company information

### Biggest Changes Tab
1. Choose from enhanced data sources including most active stocks
2. Click "🔄 Refresh Biggest Changes" to get comprehensive data
3. Review both top gainers and top losers
4. Analyze market volatility and trends

## 🔧 Configuration

### Data Sources
The application supports multiple financial data sources:
- **Yahoo Finance**: Most active, gainers, losers, trending stocks
- **MarketWatch**: Stock screener and market data
- **CNBC**: US market movers and financial news
- **Bloomberg**: Comprehensive market data
- **Reuters**: Financial markets and stock information
- **Custom URLs**: Any financial website with stock data

### Network Settings
- **Connection Timeout**: 15 seconds
- **Read Timeout**: 15 seconds
- **User Agent**: Modern browser simulation
- **Retry Logic**: Automatic fallback mechanisms

## 🐛 Troubleshooting

### Common Issues

#### Application Won't Start
- **Check Java Installation**: Ensure Java 8+ is installed and in PATH
- **Verify Permissions**: Make sure you have execute permissions on the startup script
- **Check Dependencies**: Ensure all required files are present

#### No Data Retrieved
- **Network Connection**: Verify internet connectivity
- **URL Accessibility**: Check if the selected data source is accessible
- **Firewall Settings**: Ensure the application can access external websites
- **Try Alternative Sources**: Switch to different data sources

#### Performance Issues
- **Memory Usage**: Close other applications to free up RAM
- **Network Speed**: Check your internet connection speed
- **Data Source Load**: Some sources may be slow during peak hours

### Error Messages

#### "wkhtmltopdf failed"
- **Normal Behavior**: The application automatically uses alternative methods
- **No Action Required**: This is expected if wkhtmltopdf is not installed

#### "Network error"
- **Check Connection**: Verify your internet connection
- **Try Again**: Click refresh to retry the data fetch
- **Alternative Sources**: Switch to different data sources

#### "No stock data found"
- **URL Validation**: Ensure the URL contains stock information
- **Source Selection**: Try predefined sources instead of custom URLs
- **Timing**: Some sources may not have data during off-hours

## 🔄 Updates and Maintenance

### Automatic Cleanup
- **Temporary Files**: Automatically cleaned up on application exit
- **Memory Management**: Efficient resource usage and cleanup
- **Error Recovery**: Automatic fallback mechanisms

### Manual Maintenance
- **Clear Cache**: Restart the application to clear temporary data
- **Update Sources**: Modify data source URLs as needed
- **Log Review**: Check console output for detailed information

## 📊 Data Accuracy

### Real-time Information
- **Live Data**: Fetched directly from financial websites
- **Market Hours**: Best results during market trading hours
- **Source Reliability**: Multiple sources for data verification

### Analysis Quality
- **Pattern Recognition**: Advanced algorithms for data extraction
- **Confidence Scoring**: Multi-factor analysis for reliability
- **Error Handling**: Robust mechanisms for data validation

## 🤝 Contributing

### Development
- **Code Quality**: Follow Java best practices
- **Error Handling**: Implement comprehensive error management
- **User Experience**: Maintain intuitive interface design
- **Performance**: Optimize for speed and efficiency

### Testing
- **Multiple Sources**: Test with various data sources
- **Error Scenarios**: Verify error handling and recovery
- **User Interface**: Ensure responsive and accessible design

## 📄 License

This project is part of a comprehensive stock analysis toolkit. Use responsibly and in accordance with data source terms of service.

## 🆘 Support

For issues and questions:
1. Check the troubleshooting section above
2. Review console output for detailed error messages
3. Verify system requirements and dependencies
4. Test with different data sources

---

**Stock Analyzer GUI** - Your comprehensive tool for real-time market analysis and stock monitoring! 📈
