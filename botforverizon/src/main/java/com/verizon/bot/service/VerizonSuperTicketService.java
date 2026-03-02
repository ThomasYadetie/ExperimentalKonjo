package com.verizon.bot.service;

import com.verizon.bot.config.BotConfig;
import com.verizon.bot.config.VerizonConfig;
import com.verizon.bot.util.LoggerUtil;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.slf4j.Logger;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Specialized service for Verizon SuperTicket automation
 * Handles timer countdown and rapid claim button clicking
 */
public class VerizonSuperTicketService {
    
    private static final Logger logger = LoggerUtil.getLogger(VerizonSuperTicketService.class);
    
    private final WebDriverService webDriverService;
    private final VerizonConfig config;
    private final ScheduledExecutorService scheduler;
    
    // Verizon-specific XPath selectors
    private static final String TIMER_ELEMENT_XPATH = "//div[contains(@class, 'timer') or contains(@class, 'countdown') or contains(text(), ':')]";
    private static final String CLAIM_BUTTON_XPATH = "//button[contains(text(), 'Try to Claim') or contains(text(), 'Claim') or contains(@class, 'claim')]";
    private static final String LOGIN_BUTTON_XPATH = "//button[contains(text(), 'Sign In') or contains(text(), 'Login')]";
    private static final String USERNAME_INPUT_XPATH = "//input[@type='email' or @name='username' or @id='username']";
    private static final String PASSWORD_INPUT_XPATH = "//input[@type='password' or @name='password' or @id='password']";
    private static final String SUBMIT_BUTTON_XPATH = "//button[@type='submit' or contains(text(), 'Sign In')]";
    
    // Confirmation dialog selectors
    private static final String CONFIRMATION_DIALOG_XPATH = "//div[contains(@class, 'modal') or contains(@class, 'dialog') or contains(@class, 'confirmation')]";
    private static final String YES_BUTTON_XPATH = "//button[contains(text(), 'Yes') or contains(text(), 'Confirm') or contains(text(), 'Accept') or contains(@class, 'yes') or contains(@class, 'confirm')]";
    private static final String NO_BUTTON_XPATH = "//button[contains(text(), 'No') or contains(text(), 'Cancel') or contains(text(), 'Decline') or contains(@class, 'no') or contains(@class, 'cancel')]";
    
    public VerizonSuperTicketService(WebDriverService webDriverService, VerizonConfig config) {
        this.webDriverService = webDriverService;
        this.config = config;
        this.scheduler = Executors.newScheduledThreadPool(2);
    }
    
    /**
     * Main method to handle Verizon SuperTicket claiming process
     */
    public void claimSuperTicket() {
        try {
            logger.info("Starting Verizon SuperTicket claiming process...");
            
            // Step 1: Navigate to Verizon SuperTicket page
            navigateToSuperTicketPage();
            
            // Step 2: Handle authentication if needed
            handleAuthentication();
            
            // Step 3: Wait for timer and monitor claim button
            waitForTimerAndClaim();
            
            logger.info("Verizon SuperTicket claiming process completed!");
            
        } catch (Exception e) {
            logger.error("Failed to claim SuperTicket", e);
            throw new RuntimeException("SuperTicket claiming failed", e);
        }
    }
    
    /**
     * Navigate to the Verizon SuperTicket page
     */
    private void navigateToSuperTicketPage() {
        try {
            logger.info("Navigating to Verizon SuperTicket page...");
            webDriverService.navigateTo("https://www.verizon.com/digital/nsa/secure/ui/vzup/#/superTicketDetails/");
            
            // Wait for page to load
            webDriverService.waitForPageLoad();
            
            logger.info("Successfully navigated to SuperTicket page");

            // Optional manual login wait
            int waitSec = config.getManualLoginWaitSeconds();
            if (waitSec > 0) {
                logger.info("Pausing {} seconds to allow manual login...", waitSec);
                try {
                    Thread.sleep(waitSec * 1000L);
                } catch (InterruptedException ignored) {}
            }
            
        } catch (Exception e) {
            logger.error("Failed to navigate to SuperTicket page", e);
            throw new RuntimeException("Navigation failed", e);
        }
    }
    
    /**
     * Handle Verizon authentication if required
     */
    private void handleAuthentication() {
        try {
            logger.info("Checking for authentication requirements...");
            
            // Check if we're already logged in by looking for claim button or timer
            if (isAlreadyAuthenticated()) {
                logger.info("Already authenticated, proceeding...");
                return;
            }
            
            // Look for login button
            if (webDriverService.findElementsByXPath(LOGIN_BUTTON_XPATH).size() > 0) {
                logger.info("Login required, proceeding with authentication...");
                performLogin();
            } else {
                logger.info("No authentication required");
            }
            
        } catch (Exception e) {
            logger.error("Authentication handling failed", e);
            throw new RuntimeException("Authentication failed", e);
        }
    }
    
    /**
     * Check if already authenticated
     */
    private boolean isAlreadyAuthenticated() {
        try {
            // Look for timer or claim button as indicators of being logged in
            List<WebElement> timerElements = webDriverService.findElementsByXPath(TIMER_ELEMENT_XPATH);
            List<WebElement> claimButtons = webDriverService.findElementsByXPath(CLAIM_BUTTON_XPATH);
            
            return !timerElements.isEmpty() || !claimButtons.isEmpty();
        } catch (Exception e) {
            logger.debug("Could not determine authentication status", e);
            return false;
        }
    }
    
    /**
     * Perform Verizon login
     */
    private void performLogin() {
        try {
            logger.info("Performing Verizon login...");
            
            // Click login button
            WebElement loginButton = webDriverService.findElementByXPath(LOGIN_BUTTON_XPATH);
            webDriverService.clickElement(loginButton);
            
            // Wait for login form
            Thread.sleep(2000);
            
            // Fill username
            WebElement usernameInput = webDriverService.findElementByXPath(USERNAME_INPUT_XPATH);
            usernameInput.clear();
            usernameInput.sendKeys(config.getUsername());
            
            // Fill password
            WebElement passwordInput = webDriverService.findElementByXPath(PASSWORD_INPUT_XPATH);
            passwordInput.clear();
            passwordInput.sendKeys(config.getPassword());
            
            // Submit login form
            WebElement submitButton = webDriverService.findElementByXPath(SUBMIT_BUTTON_XPATH);
            webDriverService.clickElement(submitButton);
            
            // Wait for login to complete
            Thread.sleep(3000);
            webDriverService.waitForPageLoad();
            
            logger.info("Login completed successfully");
            
        } catch (Exception e) {
            logger.error("Login failed", e);
            throw new RuntimeException("Login failed", e);
        }
    }
    
    /**
     * Wait for timer and claim when button becomes available
     */
    private void waitForTimerAndClaim() {
        try {
            logger.info("Monitoring timer and waiting for claim button...");
            
            // Start monitoring timer
            startTimerMonitoring();
            
            // Start claim button monitoring
            startClaimButtonMonitoring();
            
            // Wait for either timer to expire or claim button to become available
            waitForClaimOpportunity();
            
        } catch (Exception e) {
            logger.error("Timer and claim monitoring failed", e);
            throw new RuntimeException("Claim monitoring failed", e);
        }
    }
    
    /**
     * Start monitoring the countdown timer
     */
    private void startTimerMonitoring() {
        scheduler.scheduleAtFixedRate(() -> {
            try {
                List<WebElement> timerElements = webDriverService.findElementsByXPath(TIMER_ELEMENT_XPATH);
                if (!timerElements.isEmpty()) {
                    String timerText = timerElements.get(0).getText();
                    logger.info("Timer: {}", timerText);
                    
                    // Check if timer has expired (contains "00:00" or similar)
                    if (timerText.contains("00:00") || timerText.contains("0:00")) {
                        logger.info("Timer has expired!");
                    }
                }
            } catch (Exception e) {
                logger.debug("Timer monitoring error", e);
            }
        }, 0, 1, TimeUnit.SECONDS);
    }
    
    /**
     * Start monitoring for claim button availability
     */
    private void startClaimButtonMonitoring() {
        scheduler.scheduleAtFixedRate(() -> {
            try {
                List<WebElement> claimButtons = webDriverService.findElementsByXPath(CLAIM_BUTTON_XPATH);
                if (!claimButtons.isEmpty()) {
                    WebElement claimButton = claimButtons.get(0);
                    if (claimButton.isDisplayed() && claimButton.isEnabled()) {
                        logger.info("Claim button is available! Attempting to click...");
                        attemptClaim();
                    }
                }
            } catch (Exception e) {
                logger.debug("Claim button monitoring error", e);
            }
        }, 0, 100, TimeUnit.MILLISECONDS); // Check every 100ms for maximum speed
    }
    
    /**
     * Wait for claim opportunity (either timer expires or button becomes available)
     */
    private void waitForClaimOpportunity() {
        try {
            // Wait for up to 10 minutes for claim opportunity
            int maxWaitTime = 600; // 10 minutes in seconds
            int waitTime = 0;
            
            while (waitTime < maxWaitTime) {
                // Check if claim button is available
                List<WebElement> claimButtons = webDriverService.findElementsByXPath(CLAIM_BUTTON_XPATH);
                if (!claimButtons.isEmpty()) {
                    WebElement claimButton = claimButtons.get(0);
                    if (claimButton.isDisplayed() && claimButton.isEnabled()) {
                        logger.info("Claim button found and available!");
                        break;
                    }
                }
                
                Thread.sleep(1000); // Check every second
                waitTime++;
                
                if (waitTime % 30 == 0) { // Log every 30 seconds
                    logger.info("Still waiting for claim opportunity... ({}/{} seconds)", waitTime, maxWaitTime);
                }
            }
            
            if (waitTime >= maxWaitTime) {
                logger.warn("Timeout waiting for claim opportunity");
            }
            
        } catch (Exception e) {
            logger.error("Error waiting for claim opportunity", e);
            throw new RuntimeException("Wait for claim failed", e);
        }
    }
    
    /**
     * Attempt to claim the SuperTicket
     */
    private void attemptClaim() {
        try {
            logger.info("Attempting to claim SuperTicket...");
            
            // Find and click claim button as fast as possible
            List<WebElement> claimButtons = webDriverService.findElementsByXPath(CLAIM_BUTTON_XPATH);
            if (!claimButtons.isEmpty()) {
                WebElement claimButton = claimButtons.get(0);
                
                // Scroll to button
                webDriverService.scrollToElement(claimButton);
                
                // Click the button
                webDriverService.clickElement(claimButton);
                
                // Wait for response
                Thread.sleep(2000);
                
                logger.info("Claim button clicked successfully!");
                
                // Handle confirmation dialog if it appears
                handleConfirmationDialog();
                
                // Check for success/error messages
                checkClaimResult();
                
            } else {
                logger.warn("Claim button not found when attempting to claim");
            }
            
        } catch (Exception e) {
            logger.error("Failed to claim SuperTicket", e);
            throw new RuntimeException("Claim attempt failed", e);
        }
    }
    
    /**
     * Handle confirmation dialog that appears after clicking claim button
     */
    private void handleConfirmationDialog() {
        try {
            logger.info("Checking for confirmation dialog...");
            
            // Wait a moment for dialog to appear
            Thread.sleep(1000);
            
            // Look for confirmation dialog
            List<WebElement> confirmationDialogs = webDriverService.findElementsByXPath(config.getConfirmationDialogXPath());
            if (!confirmationDialogs.isEmpty()) {
                logger.info("Confirmation dialog found!");
                
                // Look for Yes button
                List<WebElement> yesButtons = webDriverService.findElementsByXPath(config.getYesButtonXPath());
                if (!yesButtons.isEmpty()) {
                    WebElement yesButton = yesButtons.get(0);
                    
                    if (yesButton.isDisplayed() && yesButton.isEnabled()) {
                        logger.info("Clicking 'Yes' button to confirm claim...");
                        
                        // Scroll to Yes button
                        webDriverService.scrollToElement(yesButton);
                        
                        // Click Yes button
                        webDriverService.clickElement(yesButton);
                        
                        // Wait for confirmation to process
                        Thread.sleep(2000);
                        
                        logger.info("Successfully clicked 'Yes' to confirm claim!");
                        
                    } else {
                        logger.warn("Yes button found but not clickable");
                    }
                } else {
                    logger.warn("Yes button not found in confirmation dialog");
                    
                    // Log available buttons for debugging
                    List<WebElement> allButtons = webDriverService.findElementsByXPath("//button");
                    logger.info("Available buttons in dialog: {}", allButtons.size());
                    for (WebElement button : allButtons) {
                        logger.info("Button text: '{}', classes: '{}'", 
                                   button.getText(), button.getAttribute("class"));
                    }
                }
            } else {
                logger.info("No confirmation dialog found, proceeding...");
            }
            
        } catch (Exception e) {
            logger.error("Error handling confirmation dialog", e);
            // Don't throw exception, continue with process
        }
    }
    
    /**
     * Check the result of the claim attempt
     */
    private void checkClaimResult() {
        try {
            logger.info("Checking claim result...");
            
            // Look for success indicators
            String[] successIndicators = {
                "//div[contains(text(), 'Success') or contains(text(), 'Congratulations')]",
                "//div[contains(text(), 'Claimed') or contains(text(), 'Reserved')]",
                "//div[contains(@class, 'success') or contains(@class, 'confirmed')]"
            };
            
            // Look for error indicators
            String[] errorIndicators = {
                "//div[contains(text(), 'Error') or contains(text(), 'Failed')]",
                "//div[contains(text(), 'Sold Out') or contains(text(), 'Unavailable')]",
                "//div[contains(@class, 'error') or contains(@class, 'failed')]"
            };
            
            // Check for success
            for (String indicator : successIndicators) {
                List<WebElement> elements = webDriverService.findElementsByXPath(indicator);
                if (!elements.isEmpty()) {
                    logger.info("SUCCESS: SuperTicket claimed! - {}", elements.get(0).getText());
                    return;
                }
            }
            
            // Check for errors
            for (String indicator : errorIndicators) {
                List<WebElement> elements = webDriverService.findElementsByXPath(indicator);
                if (!elements.isEmpty()) {
                    logger.warn("ERROR: Claim failed - {}", elements.get(0).getText());
                    return;
                }
            }
            
            logger.info("Claim result unclear, checking page content...");
            
        } catch (Exception e) {
            logger.error("Error checking claim result", e);
        }
    }
    
    /**
     * Clean up resources
     */
    public void cleanup() {
        try {
            if (scheduler != null && !scheduler.isShutdown()) {
                scheduler.shutdown();
                if (!scheduler.awaitTermination(5, TimeUnit.SECONDS)) {
                    scheduler.shutdownNow();
                }
            }
        } catch (Exception e) {
            logger.error("Error during cleanup", e);
        }
    }
}
