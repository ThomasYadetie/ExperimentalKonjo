package com.verizon.bot.service;

import com.verizon.bot.config.BotConfig;
import com.verizon.bot.util.LoggerUtil;
import io.github.bonigarcia.wdm.WebDriverManager;
import org.openqa.selenium.*;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.firefox.FirefoxDriver;
import org.openqa.selenium.firefox.FirefoxOptions;
import org.openqa.selenium.safari.SafariDriver;
import org.openqa.selenium.safari.SafariOptions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.slf4j.Logger;

import java.io.File;
import java.time.Duration;
import java.util.List;
import java.util.Set;

/**
 * Service class for managing WebDriver operations
 * Handles browser initialization, navigation, and cleanup
 */
public class WebDriverService {
    
    private static final Logger logger = LoggerUtil.getLogger(WebDriverService.class);
    
    private final BotConfig config;
    private WebDriver driver;
    private WebDriverWait wait;
    private JavascriptExecutor jsExecutor;
    
    public WebDriverService(BotConfig config) {
        this.config = config;
    }
    
    /**
     * Initialize the WebDriver with appropriate browser settings
     */
    public void initialize() {
        try {
            logger.info("Initializing WebDriver for browser: {}", config.getBrowserType());
            
            switch (config.getBrowserType().toLowerCase()) {
                case "chrome":
                    initializeChromeDriver();
                    break;
                case "firefox":
                    initializeFirefoxDriver();
                    break;
                case "safari":
                    initializeSafariDriver();
                    break;
                default:
                    throw new IllegalArgumentException("Unsupported browser type: " + config.getBrowserType());
            }
            
            // Configure timeouts
            driver.manage().timeouts().pageLoadTimeout(config.getPageLoadTimeout());
            driver.manage().timeouts().implicitlyWait(config.getImplicitWait());
            
            // Initialize WebDriverWait and JavascriptExecutor
            wait = new WebDriverWait(driver, config.getExplicitWait());
            jsExecutor = (JavascriptExecutor) driver;
            
            // Maximize window if not headless
            if (!config.isHeadless()) {
                driver.manage().window().maximize();
            }
            
            logger.info("WebDriver initialized successfully");
            
        } catch (Exception e) {
            logger.error("Failed to initialize WebDriver", e);
            throw new RuntimeException("WebDriver initialization failed", e);
        }
    }
    
    private void initializeChromeDriver() {
        WebDriverManager.chromedriver().setup();
        
        ChromeOptions options = new ChromeOptions();
        if (config.isHeadless()) {
            options.addArguments("--headless");
        }
        
        // Additional Chrome options for better automation
        options.addArguments("--no-sandbox");
        options.addArguments("--disable-dev-shm-usage");
        options.addArguments("--disable-gpu");
        options.addArguments("--window-size=1920,1080");
        options.addArguments("--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
        
        driver = new ChromeDriver(options);
    }
    
    private void initializeFirefoxDriver() {
        WebDriverManager.firefoxdriver().setup();
        
        FirefoxOptions options = new FirefoxOptions();
        if (config.isHeadless()) {
            options.addArguments("--headless");
        }
        
        driver = new FirefoxDriver(options);
    }
    
    private void initializeSafariDriver() {
        // Safari doesn't need WebDriverManager setup
        // Safari driver is built into Safari browser
        
        SafariOptions options = new SafariOptions();
        
        // Safari doesn't support headless mode in the same way
        // Safari will open in a visible window
        if (config.isHeadless()) {
            logger.warn("Safari doesn't support headless mode, running in visible mode");
        }
        
        // Additional Safari options for better automation
        options.setAutomaticInspection(false);
        options.setAutomaticProfiling(false);
        
        driver = new SafariDriver(options);
    }
    
    /**
     * Navigate to a specific URL
     */
    public void navigateTo(String url) {
        try {
            logger.info("Navigating to: {}", url);
            driver.get(url);
            waitForPageLoad();
        } catch (Exception e) {
            logger.error("Failed to navigate to URL: {}", url, e);
            throw new RuntimeException("Navigation failed", e);
        }
    }
    
    /**
     * Wait for page to load completely
     */
    public void waitForPageLoad() {
        try {
            wait.until(webDriver -> 
                jsExecutor.executeScript("return document.readyState").equals("complete"));
        } catch (Exception e) {
            logger.warn("Page load timeout, continuing anyway", e);
        }
    }
    
    /**
     * Find element by XPath with retry logic
     */
    public WebElement findElementByXPath(String xpath) {
        return findElementByXPath(xpath, config.getMaxRetries());
    }
    
    public WebElement findElementByXPath(String xpath, int maxRetries) {
        Exception lastException = null;
        
        for (int i = 0; i < maxRetries; i++) {
            try {
                logger.debug("Attempting to find element by XPath: {} (attempt {}/{})", xpath, i + 1, maxRetries);
                WebElement element = wait.until(driver -> driver.findElement(By.xpath(xpath)));
                logger.debug("Element found successfully");
                return element;
            } catch (Exception e) {
                lastException = e;
                logger.debug("Element not found, retrying in {} seconds...", config.getRetryDelay().getSeconds());
                try {
                    Thread.sleep(config.getRetryDelay().toMillis());
                } catch (InterruptedException ie) {
                    Thread.currentThread().interrupt();
                    throw new RuntimeException("Thread interrupted", ie);
                }
            }
        }
        
        logger.error("Failed to find element after {} attempts: {}", maxRetries, xpath);
        throw new RuntimeException("Element not found: " + xpath, lastException);
    }
    
    /**
     * Find multiple elements by XPath
     */
    public List<WebElement> findElementsByXPath(String xpath) {
        try {
            logger.debug("Finding elements by XPath: {}", xpath);
            return wait.until(driver -> driver.findElements(By.xpath(xpath)));
        } catch (Exception e) {
            logger.error("Failed to find elements by XPath: {}", xpath, e);
            throw new RuntimeException("Elements not found: " + xpath, e);
        }
    }
    
    /**
     * Click element with retry logic
     */
    public void clickElement(WebElement element) {
        try {
            // Scroll element into view
            scrollToElement(element);
            
            // Wait for element to be clickable
            wait.until(driver -> {
                try {
                    return element.isDisplayed() && element.isEnabled();
                } catch (StaleElementReferenceException e) {
                    return false;
                }
            });
            
            // Try regular click first
            try {
                element.click();
            } catch (ElementClickInterceptedException e) {
                // If regular click fails, try JavaScript click
                logger.debug("Regular click failed, trying JavaScript click");
                jsExecutor.executeScript("arguments[0].click();", element);
            }
            
            logger.debug("Element clicked successfully");
            
        } catch (Exception e) {
            logger.error("Failed to click element", e);
            throw new RuntimeException("Click failed", e);
        }
    }
    
    /**
     * Scroll element into view
     */
    public void scrollToElement(WebElement element) {
        try {
            jsExecutor.executeScript("arguments[0].scrollIntoView({behavior: 'smooth', block: 'center'});", element);
            Thread.sleep(500); // Small delay to allow scrolling
        } catch (Exception e) {
            logger.warn("Failed to scroll to element", e);
        }
    }
    
    /**
     * Execute JavaScript code
     */
    public Object executeJavaScript(String script, Object... args) {
        try {
            logger.debug("Executing JavaScript: {}", script);
            return jsExecutor.executeScript(script, args);
        } catch (Exception e) {
            logger.error("JavaScript execution failed", e);
            throw new RuntimeException("JavaScript execution failed", e);
        }
    }
    
    /**
     * Take screenshot
     */
    public void takeScreenshot(String filename) {
        if (!config.isEnableScreenshots()) {
            return;
        }
        
        try {
            File screenshotDir = new File(config.getScreenshotPath());
            if (!screenshotDir.exists()) {
                screenshotDir.mkdirs();
            }
            
            TakesScreenshot takesScreenshot = (TakesScreenshot) driver;
            File screenshot = takesScreenshot.getScreenshotAs(OutputType.FILE);
            File destination = new File(screenshotDir, filename);
            
            // Copy screenshot to destination
            java.nio.file.Files.copy(screenshot.toPath(), destination.toPath(), 
                                   java.nio.file.StandardCopyOption.REPLACE_EXISTING);
            
            logger.info("Screenshot saved: {}", destination.getAbsolutePath());
            
        } catch (Exception e) {
            logger.error("Failed to take screenshot", e);
        }
    }
    
    /**
     * Get current page title
     */
    public String getPageTitle() {
        return driver.getTitle();
    }
    
    /**
     * Get current URL
     */
    public String getCurrentUrl() {
        return driver.getCurrentUrl();
    }
    
    /**
     * Get WebDriver instance
     */
    public WebDriver getDriver() {
        return driver;
    }
    
    /**
     * Get WebDriverWait instance
     */
    public WebDriverWait getWait() {
        return wait;
    }
    
    /**
     * Get JavascriptExecutor instance
     */
    public JavascriptExecutor getJsExecutor() {
        return jsExecutor;
    }
    
    /**
     * Clean up resources
     */
    public void cleanup() {
        try {
            if (driver != null) {
                logger.info("Closing WebDriver...");
                driver.quit();
            }
        } catch (Exception e) {
            logger.error("Error during cleanup", e);
        }
    }
}
