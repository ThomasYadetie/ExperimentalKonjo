# Verizon SuperTicket Bot

A specialized automation bot designed specifically for Verizon SuperTicket claiming. This bot handles the high-speed, time-sensitive process of claiming Verizon SuperTickets when they become available.

## 🎯 Purpose

This bot is designed to:
- Navigate to Verizon SuperTicket pages
- Handle Verizon authentication
- Monitor countdown timers
- Rapidly click "Try to Claim" buttons when they become available
- Capture screenshots for debugging and verification

## ⚡ Key Features

### Timer-Based Automation
- **Real-time Timer Monitoring**: Continuously monitors countdown timers
- **Rapid Response**: Checks for claim button availability every 100ms
- **Precise Timing**: Clicks claim button within milliseconds of availability

### Verizon-Specific Integration
- **Authentication Handling**: Automatic Verizon login
- **Page Navigation**: Direct navigation to SuperTicket URLs
- **Element Detection**: Specialized XPath selectors for Verizon's interface

### High-Speed Claiming
- **Sub-second Response**: 100ms check intervals for maximum speed
- **Multiple Attempts**: Configurable retry logic
- **Error Recovery**: Automatic retry on failed attempts

## 🚀 Quick Start

### 1. Setup
```bash
cd botforverizon
mvn clean install
```

### 2. Configuration
```bash
# Copy and edit the Verizon configuration
cp verizon-config.properties.example verizon-config.properties
nano verizon-config.properties
```

### 3. Run the Bot
```bash
./run-verizon-bot.sh
```

## ⚙️ Configuration

### Essential Settings

Edit `verizon-config.properties`:

```properties
# Your Verizon credentials
verizon.username=your-verizon-email@example.com
verizon.password=your-verizon-password

# SuperTicket URL
verizon.superTicketUrl=https://www.verizon.com/digital/nsa/secure/ui/vzup/#/superTicketDetails/

# Timing settings
verizon.maxWaitTime=600          # Maximum wait time (seconds)
verizon.claimCheckInterval=100   # Check interval (milliseconds)
verizon.maxClaimAttempts=5        # Maximum claim attempts
```

### Browser Settings
```properties
verizon.browserType=safari       # chrome, firefox, or safari
verizon.headless=false           # Set to true for background operation (not supported for Safari)
```

## 🎯 How It Works

### 1. Navigation
- Bot navigates to Verizon SuperTicket page
- Handles any required authentication
- Waits for page to load completely

### 2. Timer Monitoring
- Continuously monitors countdown timers
- Logs timer status every second
- Detects when timer reaches zero

### 3. Claim Button Detection
- Rapidly scans for "Try to Claim" button
- Checks button availability every 100ms
- Verifies button is clickable

### 4. Rapid Claiming
- Clicks claim button immediately when available
- Handles confirmation dialog with Yes/No buttons
- Automatically selects "Yes" to confirm claim
- Takes screenshots before and after clicking
- Monitors for success/error messages

### 5. Result Verification
- Checks for success indicators
- Identifies error messages
- Captures final result screenshots

## 📸 Screenshot Capture

The bot automatically captures screenshots at key moments:
- `verizon_01_page_loaded.png` - Initial page load
- `verizon_02_login_form.png` - Login form (if needed)
- `verizon_03_logged_in.png` - After successful login
- `verizon_04_before_claim.png` - Before clicking claim button
- `verizon_05_after_claim.png` - After clicking claim button
- `verizon_05a_confirmation_dialog.png` - Confirmation dialog appears
- `verizon_05b_before_yes_click.png` - Before clicking Yes button
- `verizon_05c_after_yes_click.png` - After clicking Yes button
- `verizon_06_claim_result.png` - Final result

## 🔧 Advanced Configuration

### XPath Selectors

Customize selectors for different Verizon page layouts:

```properties
# Timer element (countdown display)
verizon.selectors.timerElement=//div[contains(@class, 'timer') or contains(text(), ':')]

# Claim button
verizon.selectors.claimButton=//button[contains(text(), 'Try to Claim') or contains(@class, 'claim')]

# Success messages
verizon.selectors.successMessage=//div[contains(text(), 'Success') or contains(text(), 'Claimed')]

# Error messages
verizon.selectors.errorMessage=//div[contains(text(), 'Error') or contains(text(), 'Sold Out')]

# Confirmation dialog (Yes/No buttons)
verizon.selectors.confirmationDialog=//div[contains(@class, 'modal') or contains(@class, 'dialog')]
verizon.selectors.yesButton=//button[contains(text(), 'Yes') or contains(text(), 'Confirm')]
verizon.selectors.noButton=//button[contains(text(), 'No') or contains(text(), 'Cancel')]
```

### Timing Optimization

```properties
# Faster checking (more CPU intensive)
verizon.claimCheckInterval=50    # 50ms intervals

# Slower checking (less CPU intensive)
verizon.claimCheckInterval=200    # 200ms intervals

# Maximum wait time
verizon.maxWaitTime=1200          # 20 minutes
```

## 🛠️ Troubleshooting

### Common Issues

**Bot can't find claim button:**
- Check XPath selectors in configuration
- Inspect Verizon page HTML structure
- Update selectors for current page layout

**Authentication fails:**
- Verify Verizon credentials
- Check if 2FA is enabled (may need manual intervention)
- Update login form selectors

**Timer not detected:**
- Check timer element XPath selector
- Verify page has loaded completely
- Look for different timer display formats

**Claim button not clickable:**
- Check if button is actually enabled
- Verify page hasn't changed structure
- Update claim button XPath

### Debug Mode

Enable detailed logging:

```bash
# Run with debug logging
mvn exec:java -Dexec.mainClass="com.verizon.bot.VerizonSuperTicketBot" -Dlogback.configurationFile=logback-debug.xml
```

### Manual Testing

Test selectors manually:

```java
// Test timer detection
List<WebElement> timers = driver.findElements(By.xpath("//div[contains(@class, 'timer')]"));
System.out.println("Found " + timers.size() + " timer elements");

// Test claim button detection
List<WebElement> claimButtons = driver.findElements(By.xpath("//button[contains(text(), 'Try to Claim')]"));
System.out.println("Found " + claimButtons.size() + " claim buttons");
```

## ⚠️ Important Considerations

### Legal and Ethical
- **Terms of Service**: Ensure compliance with Verizon's terms
- **Rate Limiting**: Bot includes appropriate delays
- **Respectful Usage**: Don't overwhelm Verizon's servers
- **Fair Play**: Use responsibly and ethically

### Technical Limitations
- **Page Changes**: Verizon may update their interface
- **Anti-Bot Measures**: Verizon may implement bot detection
- **Network Issues**: Internet connectivity affects performance
- **Browser Updates**: WebDriver compatibility with browser versions

### Best Practices
- **Test First**: Run in headless mode for testing
- **Monitor Logs**: Check logs for errors and issues
- **Update Selectors**: Keep XPath selectors current
- **Respect Limits**: Don't run multiple instances simultaneously

## 📊 Performance Metrics

### Typical Performance
- **Page Load**: 2-5 seconds
- **Authentication**: 3-8 seconds
- **Timer Detection**: < 1 second
- **Claim Response**: < 100ms
- **Total Process**: 5-15 seconds

### Optimization Tips
- Use Chrome for best performance
- Ensure stable internet connection
- Close unnecessary applications
- Run on fast hardware
- Use wired internet connection

## 🔄 Updates and Maintenance

### Regular Updates
- Monitor Verizon page changes
- Update XPath selectors as needed
- Test with new browser versions
- Review and update configuration

### Version Control
- Keep track of selector changes
- Document any manual interventions
- Test updates before production use
- Maintain backup configurations

## 📞 Support

For issues specific to Verizon SuperTicket automation:
- Check screenshot captures for visual debugging
- Review logs for error details
- Test selectors manually in browser
- Update configuration as needed

## 🎯 Success Tips

1. **Pre-positioning**: Run bot before tickets go live
2. **Fast Hardware**: Use powerful computer with fast internet
3. **Stable Connection**: Ensure reliable internet connection
4. **Updated Selectors**: Keep XPath selectors current
5. **Practice Runs**: Test with non-critical events first

Remember: This bot is designed for legitimate use only and should be used responsibly in accordance with Verizon's terms of service.
