package com.verizon.bot;

import com.verizon.bot.config.VerizonConfig;
import com.verizon.bot.service.VerizonSuperTicketService;
import com.verizon.bot.service.WebDriverService;
import com.verizon.bot.util.LoggerUtil;
import org.slf4j.Logger;
import org.openqa.selenium.WebElement;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Specialized bot for Verizon SuperTicket automation
 * Handles timer countdown and rapid claim button clicking
 */
public class VerizonSuperTicketBot {
    
    private static final Logger logger = LoggerUtil.getLogger(VerizonSuperTicketBot.class);
    
    private final VerizonConfig config;
    private final WebDriverService webDriverService;
    private final VerizonSuperTicketService superTicketService;
    
    public VerizonSuperTicketBot(VerizonConfig config) {
        this.config = config;
        this.webDriverService = new WebDriverService(config);
        this.superTicketService = new VerizonSuperTicketService(webDriverService, config);
    }
    
    /**
     * Main method to run the Verizon SuperTicket bot
     */
    public static void main(String[] args) {
        try {
            VerizonConfig config = VerizonConfig.loadFromProperties();
            VerizonSuperTicketBot bot = new VerizonSuperTicketBot(config);
            
            logger.info("Starting Verizon SuperTicket Bot...");
            logger.info("Target URL: {}", config.getSuperTicketUrl());
            logger.info("Max wait time: {} seconds", config.getMaxWaitTime());
            logger.info("Claim check interval: {} ms", config.getClaimCheckInterval());
            
            bot.run();
            
        } catch (Exception e) {
            logger.error("Failed to start Verizon SuperTicket Bot", e);
            System.exit(1);
        }
    }
    
    /**
     * Execute the Verizon SuperTicket claiming process
     */
    public void run() {
        try {
            logger.info("Initializing Verizon SuperTicket automation...");
            
            // Initialize web driver
            webDriverService.initialize();
            
            // Navigate to SuperTicket page
            webDriverService.navigateTo(config.getSuperTicketUrl());

            // Optional manual login wait (fallback to 40s if not configured)
            int loginWait = config.getManualLoginWaitSeconds() > 0 ? config.getManualLoginWaitSeconds() : 40;
            logger.info("Waiting {} seconds for manual login (if required)...", loginWait);
            try { Thread.sleep(loginWait * 1000L); } catch (InterruptedException ignored) {}

            logger.info("Starting integrated timer monitoring and claim attempts...");

            // Optimized monitoring loop - no screenshots, single claim attempt
            final int PRINT_INTERVAL_SECONDS = 15;
            final int TASK_COUNT_INTERVAL = 3;
            final int FAST_POLL_THRESHOLD_SECONDS = 5 * 60; // 5 minutes
            final int FAST_POLL_INTERVAL_MS = 100; // 0.1 seconds for maximum speed
            final Pattern HMS_PATTERN = Pattern.compile("(\\d{1,2}):(\\d{2}):(\\d{2})");

            int taskCount = 0;
            int claimAttempts = 0; // Track number of claim attempts
            DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

            while (true) {
                boolean timerDisappeared = false;
                boolean claimClickable = false;
                WebElement claimButtonEl = null;
                
                try {
                    List<WebElement> timers = webDriverService.findElementsByXPath(config.getTimerElementXPath());
                    String timerText = timers.isEmpty() ? "NOT_FOUND" : timers.get(0).getText();
                    logger.info("[{}] CURRENT_TIMER={}", LocalDateTime.now().format(fmt), timerText);

                    taskCount++;
                    if (taskCount % TASK_COUNT_INTERVAL == 0) {
                        logger.info("=== {} TASKS COMPLETED - Timer check #{} ===", taskCount, (taskCount - 3));
                    }

                    // Check if timer has disappeared (countdown reached zero)
                    timerDisappeared = "NOT_FOUND".equals(timerText);
                    
                    // Check if claim button is active
                    List<WebElement> claimButtons = webDriverService.findElementsByXPath(config.getClaimButtonXPath());
                    if (!claimButtons.isEmpty()) {
                        claimButtonEl = claimButtons.get(0);
                        try {
                            String ariaDisabled = claimButtonEl.getAttribute("aria-disabled");
                            String disabledAttr = claimButtonEl.getAttribute("disabled");
                            claimClickable = (ariaDisabled == null || ariaDisabled.equalsIgnoreCase("false")) && 
                                           disabledAttr == null && 
                                           claimButtonEl.isDisplayed() && 
                                           claimButtonEl.isEnabled();
                        } catch (Exception ignored) { /* stale or detached */ }
                    }

                    // Continuously try to claim when timer disappears OR when claim button becomes active
                    if (timerDisappeared || claimClickable) {
                        if (claimButtonEl != null && claimClickable) {
                            try {
                                claimAttempts++;
                                logger.info("=== CLAIM ATTEMPT #{} - Button Active - Clicking as fast as possible ===", claimAttempts);
                                
                                webDriverService.scrollToElement(claimButtonEl);
                                webDriverService.clickElement(claimButtonEl);
                                logger.info("=== CLAIM BUTTON CLICKED (Attempt #{}) ===", claimAttempts);
                                
                                // Handle confirmation dialog: click Yes
                                Thread.sleep(50); // Minimal wait for dialog
                                List<WebElement> dialogs = webDriverService.findElementsByXPath(config.getConfirmationDialogXPath());
                                if (!dialogs.isEmpty()) {
                                    List<WebElement> yesBtns = webDriverService.findElementsByXPath(config.getYesButtonXPath());
                                    if (!yesBtns.isEmpty()) {
                                        WebElement yes = yesBtns.get(0);
                                        try {
                                            if (yes.isDisplayed() && yes.isEnabled()) {
                                                webDriverService.scrollToElement(yes);
                                                webDriverService.clickElement(yes);
                                                logger.info("=== YES clicked to confirm claim (Attempt #{}) ===", claimAttempts);
                                            }
                                        } catch (Exception ignored) {}
                                    }
                                }
                                
                                // Brief check for result after each attempt
                                Thread.sleep(100);
                                checkClaimResult();
                                
                            } catch (Exception clickErr) {
                                logger.warn("CLAIM_CLICK_ERROR (Attempt #{}): {}", claimAttempts, clickErr.getMessage());
                            }
                        } else if (timerDisappeared) {
                            logger.info("=== TIMER DISAPPEARED - Looking for claim button ===");
                        }
                    }
                    
                } catch (Exception e) {
                    logger.warn("[{}] CURRENT_TIMER=ERROR: {}", LocalDateTime.now().format(fmt), e.getMessage());
                    taskCount++;
                    if (taskCount % TASK_COUNT_INTERVAL == 0) {
                        logger.info("=== {} TASKS COMPLETED - Error handling ===", taskCount);
                    }
                }

                // Dynamic polling interval: 15s normally, ultra-fast when claim button is available
                int sleepMs = PRINT_INTERVAL_SECONDS * 1000;
                try {
                    List<WebElement> timersNow = webDriverService.findElementsByXPath(config.getTimerElementXPath());
                    String t = timersNow.isEmpty() ? "" : timersNow.get(0).getText();
                    int remaining = parseRemainingSeconds(t, HMS_PATTERN);
                    if (remaining > 0 && remaining <= FAST_POLL_THRESHOLD_SECONDS) {
                        sleepMs = FAST_POLL_INTERVAL_MS;
                    }
                } catch (Exception ignore) { }
                
                // If claim button is available or timer disappeared, use ultra-fast polling
                if (timerDisappeared || claimClickable) {
                    sleepMs = 10; // 10ms for maximum speed when claiming
                }
                
                Thread.sleep(sleepMs);
            }
            
        } catch (Exception e) {
            logger.error("Error during Verizon SuperTicket automation", e);
            throw new RuntimeException("Verizon SuperTicket automation failed", e);
        } finally {
            logger.info("Cleaning up resources...");
            webDriverService.cleanup();
        }
    }

    private int parseRemainingSeconds(String timerText, Pattern hmsPattern) {
        if (timerText == null) return -1;
        Matcher m = hmsPattern.matcher(timerText);
        if (!m.find()) return -1;
        try {
            int h = Integer.parseInt(m.group(1));
            int mnt = Integer.parseInt(m.group(2));
            int s = Integer.parseInt(m.group(3));
            return h * 3600 + mnt * 60 + s;
        } catch (NumberFormatException nfe) {
            return -1;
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
            
            logger.info("Claim result unclear, continuing to monitor...");
            
        } catch (Exception e) {
            logger.error("Error checking claim result", e);
        }
    }
    
    /**
     * Get the current automation status
     */
    public String getStatus() {
        return "Verizon SuperTicket Bot - " + superTicketService.getClass().getSimpleName();
    }
    
    /**
     * Stop the automation process
     */
    public void stop() {
        logger.info("Stopping Verizon SuperTicket bot...");
        superTicketService.cleanup();
        webDriverService.cleanup();
    }
}
