# Quick Start Guide

Get your ticketing automation bot up and running in minutes!

## Prerequisites

- Java 11+ installed
- Maven 3.6+ installed
- Chrome or Firefox browser

## 1. Setup

```bash
# Navigate to the project directory
cd botforverizon

# Install dependencies
mvn clean install
```

## 2. Configuration

```bash
# Copy the example configuration
cp config.properties.example config.properties

# Edit the configuration file
nano config.properties
```

### Essential Configuration

Update these key settings in `config.properties`:

```properties
# Your target ticketing website
bot.website.baseUrl=https://your-ticketing-site.com

# Your login credentials
bot.user.username=your-email@example.com
bot.user.password=your-password

# What tickets you want
bot.tickets.eventName=Concert Name
bot.tickets.maxPrice=500
bot.tickets.quantity=2
```

## 3. Run the Bot

### Option A: Using the runner script
```bash
./run-bot.sh
```

### Option B: Using Maven directly
```bash
mvn exec:java -Dexec.mainClass="com.verizon.bot.TicketingBot"
```

### Option C: Build and run JAR
```bash
mvn clean package
java -jar target/ticketing-automation-bot-1.0.0.jar
```

## 4. Monitor Progress

The bot will:
- Take screenshots at key steps (saved in `./screenshots/`)
- Log progress to console and `logs/ticketing-bot.log`
- Show current status and any errors

## 5. Customize for Your Website

### Update XPath Selectors

Inspect your target website and update the XPath selectors in `config.properties`:

```properties
# Example: Update these based on your website's HTML
bot.selectors.ticketList=//div[@class='ticket-container']//div[@class='ticket-item']
bot.selectors.addToCart=//button[@data-action='add-to-cart']
```

### Common XPath Patterns

```xpath
# By class name
//div[@class='ticket-item']

# By text content
//button[contains(text(), 'Add to Cart')]

# By attribute
//input[@name='email']

# By ID
//div[@id='ticket-list']

# Multiple conditions
//button[@class='btn' and contains(text(), 'Buy')]
```

## 6. Troubleshooting

### Common Issues

**Bot can't find elements:**
- Check XPath selectors in configuration
- Inspect website HTML structure
- Try different XPath expressions

**Login fails:**
- Verify credentials are correct
- Check login URL is correct
- Update login button XPath

**Tickets not found:**
- Check search criteria (event name, date)
- Verify search button XPath
- Check ticket list container XPath

### Debug Mode

Enable debug logging by creating `logback.xml`:

```xml
<configuration>
    <root level="DEBUG">
        <appender-ref ref="STDOUT" />
    </root>
</configuration>
```

### Screenshots

Screenshots are automatically saved to `./screenshots/` for debugging:
- `01_website_loaded.png` - Initial page load
- `02_search_page.png` - Search form
- `03_search_form_filled.png` - Form filled
- `04_search_results.png` - Search results
- `05_ticket_selected.png` - Ticket selection
- `06_ticket_added_to_cart.png` - Cart update
- `07_checkout_page.png` - Checkout page
- `08_checkout_form_filled.png` - Checkout form
- `09_purchase_completed.png` - Final confirmation

## 7. Advanced Usage

### Programmatic Usage

```java
import com.verizon.bot.TicketingBot;
import com.verizon.bot.config.BotConfig;

// Create custom configuration
BotConfig config = new BotConfig();
config.setBaseUrl("https://example.com");
config.setEventName("My Event");
config.setMaxPrice(300);

// Run the bot
TicketingBot bot = new TicketingBot(config);
bot.run();
```

### Custom Ticket Selection

```java
// Override ticket selection logic
List<TicketSelection> tickets = automationService.searchForTickets();
TicketSelection bestTicket = tickets.stream()
    .filter(t -> t.getPrice().doubleValue() < 200)
    .max(Comparator.comparing(TicketSelection::getPrice))
    .orElse(tickets.get(0));
```

## 8. Best Practices

1. **Test First**: Run in headless mode for testing
2. **Rate Limiting**: Add delays between requests
3. **Error Handling**: Monitor logs for failures
4. **Legal Compliance**: Check website terms of service
5. **Respectful Usage**: Don't overwhelm the server

## 9. Support

- Check the full README.md for detailed documentation
- Review configuration options in config.properties.example
- Examine example-usage.java for code examples
- Check logs for error details

## 10. Next Steps

- Customize XPath selectors for your target website
- Adjust ticket selection criteria
- Add custom JavaScript execution if needed
- Implement additional error handling
- Add more sophisticated ticket scoring logic
