package com.verizon.bot.config;

import org.apache.commons.configuration2.Configuration;
import org.apache.commons.configuration2.builder.fluent.Configurations;
import org.apache.commons.configuration2.ex.ConfigurationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.time.Duration;

/**
 * Configuration class for the ticketing bot
 * Loads settings from properties file and provides default values
 */
public class BotConfig {
    
    private static final Logger logger = LoggerFactory.getLogger(BotConfig.class);
    
    // Website configuration
    protected String baseUrl;
    protected String loginUrl;
    protected String searchUrl;
    protected String checkoutUrl;
    
    // Browser configuration
    protected String browserType;
    protected boolean headless;
    protected Duration pageLoadTimeout;
    protected Duration implicitWait;
    protected Duration explicitWait;
    
    // User credentials
    protected String username;
    protected String password;
    
    // Ticket selection criteria
    private String eventName;
    private String preferredDate;
    private int maxPrice;
    private int minPrice;
    private int quantity;
    private String preferredSection;
    
    // Automation settings
    private int maxRetries;
    private Duration retryDelay;
    private boolean enableScreenshots;
    private String screenshotPath;
    
    // XPath selectors
    private String loginButtonXPath;
    private String searchButtonXPath;
    private String ticketListXPath;
    private String addToCartButtonXPath;
    private String checkoutButtonXPath;
    
    public BotConfig() {
        // Set default values
        this.browserType = "chrome";
        this.headless = false;
        this.pageLoadTimeout = Duration.ofSeconds(30);
        this.implicitWait = Duration.ofSeconds(10);
        this.explicitWait = Duration.ofSeconds(20);
        this.maxRetries = 3;
        this.retryDelay = Duration.ofSeconds(2);
        this.enableScreenshots = true;
        this.screenshotPath = "./screenshots";
        this.quantity = 1;
    }
    
    /**
     * Load configuration from properties file
     */
    public static BotConfig loadFromProperties() {
        BotConfig config = new BotConfig();
        
        try {
            Configurations configs = new Configurations();
            Configuration properties = configs.properties(new File("config.properties"));
            
            // Load website configuration
            config.baseUrl = properties.getString("bot.website.baseUrl", "https://example-ticketing.com");
            config.loginUrl = properties.getString("bot.website.loginUrl", config.baseUrl + "/login");
            config.searchUrl = properties.getString("bot.website.searchUrl", config.baseUrl + "/search");
            config.checkoutUrl = properties.getString("bot.website.checkoutUrl", config.baseUrl + "/checkout");
            
            // Load browser configuration
            config.browserType = properties.getString("bot.browser.type", "chrome");
            config.headless = properties.getBoolean("bot.browser.headless", false);
            config.pageLoadTimeout = Duration.ofSeconds(properties.getInt("bot.browser.pageLoadTimeout", 30));
            config.implicitWait = Duration.ofSeconds(properties.getInt("bot.browser.implicitWait", 10));
            config.explicitWait = Duration.ofSeconds(properties.getInt("bot.browser.explicitWait", 20));
            
            // Load user credentials
            config.username = properties.getString("bot.user.username", "");
            config.password = properties.getString("bot.user.password", "");
            
            // Load ticket criteria
            config.eventName = properties.getString("bot.tickets.eventName", "");
            config.preferredDate = properties.getString("bot.tickets.preferredDate", "");
            config.maxPrice = properties.getInt("bot.tickets.maxPrice", 1000);
            config.minPrice = properties.getInt("bot.tickets.minPrice", 0);
            config.quantity = properties.getInt("bot.tickets.quantity", 1);
            config.preferredSection = properties.getString("bot.tickets.preferredSection", "");
            
            // Load automation settings
            config.maxRetries = properties.getInt("bot.automation.maxRetries", 3);
            config.retryDelay = Duration.ofSeconds(properties.getInt("bot.automation.retryDelay", 2));
            config.enableScreenshots = properties.getBoolean("bot.automation.enableScreenshots", true);
            config.screenshotPath = properties.getString("bot.automation.screenshotPath", "./screenshots");
            
            // Load XPath selectors
            config.loginButtonXPath = properties.getString("bot.selectors.loginButton", "//button[contains(@class, 'login')]");
            config.searchButtonXPath = properties.getString("bot.selectors.searchButton", "//button[contains(@class, 'search')]");
            config.ticketListXPath = properties.getString("bot.selectors.ticketList", "//div[contains(@class, 'ticket-item')]");
            config.addToCartButtonXPath = properties.getString("bot.selectors.addToCart", "//button[contains(@class, 'add-to-cart')]");
            config.checkoutButtonXPath = properties.getString("bot.selectors.checkout", "//button[contains(@class, 'checkout')]");
            
            logger.info("Configuration loaded successfully");
            
        } catch (ConfigurationException e) {
            logger.warn("Could not load config.properties, using default values", e);
        }
        
        return config;
    }
    
    // Getters
    public String getBaseUrl() { return baseUrl; }
    public String getLoginUrl() { return loginUrl; }
    public String getSearchUrl() { return searchUrl; }
    public String getCheckoutUrl() { return checkoutUrl; }
    public String getBrowserType() { return browserType; }
    public boolean isHeadless() { return headless; }
    public Duration getPageLoadTimeout() { return pageLoadTimeout; }
    public Duration getImplicitWait() { return implicitWait; }
    public Duration getExplicitWait() { return explicitWait; }
    public String getUsername() { return username; }
    public String getPassword() { return password; }
    public String getEventName() { return eventName; }
    public String getPreferredDate() { return preferredDate; }
    public int getMaxPrice() { return maxPrice; }
    public int getMinPrice() { return minPrice; }
    public int getQuantity() { return quantity; }
    public String getPreferredSection() { return preferredSection; }
    public int getMaxRetries() { return maxRetries; }
    public Duration getRetryDelay() { return retryDelay; }
    public boolean isEnableScreenshots() { return enableScreenshots; }
    public String getScreenshotPath() { return screenshotPath; }
    public String getLoginButtonXPath() { return loginButtonXPath; }
    public String getSearchButtonXPath() { return searchButtonXPath; }
    public String getTicketListXPath() { return ticketListXPath; }
    public String getAddToCartButtonXPath() { return addToCartButtonXPath; }
    public String getCheckoutButtonXPath() { return checkoutButtonXPath; }
}
