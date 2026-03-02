# Safari Setup Guide for Verizon SuperTicket Bot

## 🍎 Safari Configuration Required

To use Safari with the Verizon SuperTicket bot, you need to enable remote automation in Safari settings.

### Step 1: Enable Safari Developer Menu

1. **Open Safari**
2. **Go to Safari menu** → **Preferences** (or press `Cmd + ,`)
3. **Click on the "Advanced" tab**
4. **Check the box** "Show Develop menu in menu bar"
5. **Close the Preferences window**

### Step 2: Enable Remote Automation

1. **Go to Safari menu** → **Develop** → **Allow Remote Automation**
2. **Check the box** to enable remote automation
3. **You may see a security dialog** - click "Allow" if prompted

### Step 3: Verify Safari WebDriver Support

1. **Open Terminal** and run:
   ```bash
   /usr/bin/safaridriver --enable
   ```
2. **Enter your password** when prompted
3. **You should see**: "SafariDriver is now enabled"

### Step 4: Test Safari Configuration

Run the bot to test Safari configuration:

```bash
./run-verizon-bot.sh
```

## 🔧 Safari-Specific Settings

### Configuration Options

In `verizon-config.properties`:

```properties
# Browser Configuration
verizon.browserType=safari
verizon.headless=false  # Safari doesn't support headless mode
```

### Safari Limitations

- **No Headless Mode**: Safari doesn't support headless automation
- **Manual Setup Required**: Must enable remote automation manually
- **macOS Only**: Safari WebDriver only works on macOS
- **Security Prompts**: May require additional security permissions

## 🚨 Troubleshooting

### Common Issues

**"Allow remote automation" not found:**
- Make sure you've enabled the Develop menu first
- Restart Safari after enabling the Develop menu

**"SafariDriver is not enabled":**
- Run: `/usr/bin/safaridriver --enable`
- Enter your password when prompted
- Restart Safari

**Permission denied:**
- Make sure you're running the command with appropriate permissions
- Try running Terminal as administrator

**Safari crashes or doesn't respond:**
- Close all Safari windows
- Restart Safari
- Try running the bot again

### Alternative: Use Chrome or Firefox

If Safari setup is problematic, you can switch to Chrome or Firefox:

```properties
# In verizon-config.properties
verizon.browserType=chrome  # or firefox
verizon.headless=true      # Chrome/Firefox support headless mode
```

## 🎯 Safari Advantages

- **Native macOS Integration**: Better performance on Mac
- **No Driver Downloads**: Safari driver is built-in
- **Better Security**: Uses system security features
- **Faster Startup**: No external driver downloads needed

## 📋 Quick Setup Checklist

- [ ] Enable Safari Develop menu
- [ ] Enable "Allow Remote Automation"
- [ ] Run `/usr/bin/safaridriver --enable`
- [ ] Test bot with Safari configuration
- [ ] Verify screenshots are captured correctly

## 🔄 Switching Between Browsers

You can easily switch between browsers by changing the configuration:

```properties
# For Safari
verizon.browserType=safari

# For Chrome
verizon.browserType=chrome

# For Firefox  
verizon.browserType=firefox
```

## 📞 Support

If you encounter issues with Safari setup:

1. **Check Safari version**: Ensure you're using a recent version of Safari
2. **macOS version**: Safari WebDriver requires macOS 10.13 or later
3. **Permissions**: Make sure you have admin privileges for driver setup
4. **Alternative browsers**: Consider using Chrome or Firefox if Safari issues persist

Remember: Safari setup is a one-time configuration. Once enabled, the bot will work seamlessly with Safari for all future runs.
