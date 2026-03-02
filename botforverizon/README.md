# Ticketing Automation Bot

A sophisticated Java-based automation bot designed to automate the user journey on ticketing websites. This bot uses web scraping, XPath element manipulation, and JavaScript execution to quickly navigate, select tickets, and complete the checkout process.

## Features

- **Web Scraping**: Automated data extraction from ticketing websites
- **XPath Navigation**: Precise element selection and interaction using XPath selectors
- **JavaScript Execution**: Advanced browser automation with JavaScript injection
- **Smart Ticket Selection**: Intelligent ticket selection based on price, section, and availability
- **Automated Checkout**: Complete checkout process automation
- **Screenshot Capture**: Automatic screenshot capture for debugging and monitoring
- **Retry Logic**: Robust error handling with configurable retry mechanisms
- **Multi-Browser Support**: Chrome, Firefox, and Safari browser support
- **Configurable**: Extensive configuration options via properties file

## Prerequisites

- Java 11 or higher
- Maven 3.6 or higher
- Chrome, Firefox, or Safari browser (for WebDriver)

### Safari Setup (macOS only)

If using Safari, you need to enable remote automation:
1. Safari → Preferences → Advanced → Check "Show Develop menu in menu bar"
2. Safari → Develop → Allow Remote Automation
3. Run: `/usr/bin/safaridriver --enable`

See [SAFARI_SETUP.md](SAFARI_SETUP.md) for detailed Safari configuration instructions.

## Installation

1. Clone or download the project
2. Navigate to the project directory:
   ```bash
   cd botforverizon
   ```

3. Install dependencies:
   ```bash
   mvn clean install
   ```

## Configuration

1. Copy the example configuration:
   ```bash
   cp config.properties.example config.properties
   ```

2. Edit `config.properties` with your specific settings:
   ```properties
   # Website Configuration
   bot.website.baseUrl=https://your-ticketing-website.com
   
   # User Credentials
   bot.user.username=your-email@example.com
   bot.user.password=your-password
   
   # Ticket Criteria
   bot.tickets.eventName=Concert Name
   bot.tickets.preferredDate=2024-12-25
   bot.tickets.maxPrice=500
   bot.tickets.quantity=2
   ```

## Usage

### Basic Usage

Run the bot with default configuration:

```bash
mvn exec:java -Dexec.mainClass="com.verizon.bot.TicketingBot"
```

### Programmatic Usage

```java
import com.verizon.bot.TicketingBot;
import com.verizon.bot.config.BotConfig;

// Load configuration
BotConfig config = BotConfig.loadFromProperties();

// Create and run bot
TicketingBot bot = new TicketingBot(config);
bot.run();
```

### Custom Configuration

```java
import com.verizon.bot.TicketingBot;
import com.verizon.bot.config.BotConfig;

// Create custom configuration
BotConfig config = new BotConfig();
config.setBaseUrl("https://example-tickets.com");
config.setEventName("Rock Concert");
config.setMaxPrice(300);
config.setQuantity(1);

// Run bot with custom config
TicketingBot bot = new TicketingBot(config);
bot.run();
```

## Configuration Options

### Website Settings
- `bot.website.baseUrl`: Base URL of the ticketing website
- `bot.website.loginUrl`: Login page URL
- `bot.website.searchUrl`: Search page URL
- `bot.website.checkoutUrl`: Checkout page URL

### Browser Settings
- `bot.browser.type`: Browser type (chrome/firefox)
- `bot.browser.headless`: Run browser in headless mode
- `bot.browser.pageLoadTimeout`: Page load timeout in seconds
- `bot.browser.implicitWait`: Implicit wait time in seconds

### User Settings
- `bot.user.username`: Your login username/email
- `bot.user.password`: Your login password

### Ticket Criteria
- `bot.tickets.eventName`: Name of the event to search for
- `bot.tickets.preferredDate`: Preferred event date
- `bot.tickets.maxPrice`: Maximum ticket price
- `bot.tickets.minPrice`: Minimum ticket price
- `bot.tickets.quantity`: Number of tickets to purchase
- `bot.tickets.preferredSection`: Preferred seating section

### Automation Settings
- `bot.automation.maxRetries`: Maximum retry attempts
- `bot.automation.retryDelay`: Delay between retries in seconds
- `bot.automation.enableScreenshots`: Enable screenshot capture
- `bot.automation.screenshotPath`: Path to save screenshots

### XPath Selectors
- `bot.selectors.loginButton`: XPath for login button
- `bot.selectors.searchButton`: XPath for search button
- `bot.selectors.ticketList`: XPath for ticket list container
- `bot.selectors.addToCart`: XPath for add to cart button
- `bot.selectors.checkout`: XPath for checkout button

## Advanced Features

### Custom XPath Selectors

The bot uses XPath selectors to find elements on the page. You can customize these selectors based on your target website:

```properties
# Example custom selectors for a specific website
bot.selectors.ticketList=//div[@class='ticket-container']//div[@class='ticket-item']
bot.selectors.addToCart=//button[@data-action='add-to-cart']
bot.selectors.checkout=//a[@href='/checkout']
```

### JavaScript Execution

The bot can execute custom JavaScript code for advanced interactions:

```java
// Execute custom JavaScript
webDriverService.executeJavaScript("document.querySelector('.custom-element').click();");
```

### Screenshot Capture

Screenshots are automatically captured at key points:
- Website loaded
- Search form filled
- Search results
- Ticket selected
- Checkout process
- Purchase completed

## Error Handling

The bot includes comprehensive error handling:

- **Retry Logic**: Automatic retry for failed operations
- **Element Detection**: Robust element finding with multiple strategies
- **Timeout Handling**: Configurable timeouts for different operations
- **Exception Recovery**: Graceful handling of unexpected errors

## Logging

The bot uses SLF4J with Logback for logging. Log levels can be configured in `logback.xml`:

```xml
<configuration>
    <appender name="STDOUT" class="ch.qos.logback.core.ConsoleAppender">
        <encoder>
            <pattern>%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>
    
    <root level="INFO">
        <appender-ref ref="STDOUT" />
    </root>
</configuration>
```

## Testing

Run the test suite:

```bash
mvn test
```

## Building

Build the project:

```bash
mvn clean package
```

This creates a JAR file in the `target/` directory that can be run with:

```bash
java -jar target/ticketing-automation-bot-1.0.0.jar
```

## Troubleshooting

### Common Issues

1. **WebDriver Issues**: Ensure Chrome/Firefox is installed and WebDriverManager can download drivers
2. **Element Not Found**: Check and update XPath selectors in configuration
3. **Timeout Issues**: Increase timeout values in configuration
4. **Login Failures**: Verify credentials and login URL

### Debug Mode

Enable debug logging by setting the log level to DEBUG in your logging configuration.

### Screenshots

Screenshots are automatically saved to the configured directory for debugging purposes.

## Legal and Ethical Considerations

- **Terms of Service**: Ensure compliance with the ticketing website's terms of service
- **Rate Limiting**: Implement appropriate delays to avoid overwhelming the server
- **Respectful Usage**: Use the bot responsibly and ethically
- **Legal Compliance**: Ensure your usage complies with applicable laws and regulations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the configuration options
