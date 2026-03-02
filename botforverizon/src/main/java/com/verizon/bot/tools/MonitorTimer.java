package com.verizon.bot.tools;

import com.verizon.bot.config.VerizonConfig;
import com.verizon.bot.service.WebDriverService;
import org.openqa.selenium.WebElement;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class MonitorTimer {
    private static final int WAIT_SECONDS_FOR_LOGIN = 40;
    private static final int PRINT_INTERVAL_SECONDS = 15; // every 15 seconds
    private static final int TASK_COUNT_INTERVAL = 3; // show progress every 3 tasks
    private static final String AVAILABLE_PREFIX = "Available in";
    private static final int FAST_POLL_THRESHOLD_SECONDS = 5 * 60; // 5 minutes
    private static final int FAST_POLL_INTERVAL_MS = 500; // 0.5 seconds
    private static final Pattern HMS_PATTERN = Pattern.compile("(\\d{1,2}):(\\d{2}):(\\d{2})");

    public static void main(String[] args) {
        VerizonConfig config = VerizonConfig.loadFromProperties();
        WebDriverService web = new WebDriverService(config);
        int taskCount = 0;
        
        try {
            System.out.println("***********TASK 1: Initializing WebDriver ***********");
            web.initialize();
            taskCount++;
            
            System.out.println("*********** TASK 2: Navigating to Verizon page ===");
            web.navigateTo(config.getSuperTicketUrl());
            taskCount++;
            
            System.out.println("*********** TASK 3: Waiting for manual login (" + WAIT_SECONDS_FOR_LOGIN + " seconds) ===");
            Thread.sleep(WAIT_SECONDS_FOR_LOGIN * 1000L);
            taskCount++;
            
            System.out.println("=== " + taskCount + " TASKS COMPLETED - Starting timer monitoring ===");

            // Loop printing the timer every 15 seconds
            DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
            while (true) {
                try {
                    List<WebElement> timers = web.findElementsByXPath(config.getTimerElementXPath());
                    String timerText = timers.isEmpty() ? "NOT_FOUND" : timers.get(0).getText();
                    System.out.println("[" + LocalDateTime.now().format(fmt) + "] CURRENT_TIMER=" + timerText);
                    
                    taskCount++;
                    if (taskCount % TASK_COUNT_INTERVAL == 0) {
                        System.out.println("=== " + taskCount + " TASKS COMPLETED - Timer check #" + (taskCount - 3) + " ===");
                    }

                    // If timer reaches zero or element indicates availability, attempt to claim
                    if (!"NOT_FOUND".equals(timerText)) {
                        String normalized = timerText.trim();
                        boolean looksZero = normalized.contains(AVAILABLE_PREFIX) && (normalized.contains("00:00:00") || normalized.matches(".*00:00(:0[0-5])?.*"));

                        // Also proactively try when the claim button becomes enabled
                        List<WebElement> claimButtons = web.findElementsByXPath(config.getClaimButtonXPath());
                        boolean claimClickable = false;
                        WebElement claimButtonEl = null;
                        if (!claimButtons.isEmpty()) {
                            claimButtonEl = claimButtons.get(0);
                            String ariaDisabled = claimButtonEl.getAttribute("aria-disabled");
                            String disabledAttr = claimButtonEl.getAttribute("disabled");
                            claimClickable = (ariaDisabled == null || ariaDisabled.equalsIgnoreCase("false")) && disabledAttr == null && claimButtonEl.isDisplayed() && claimButtonEl.isEnabled();
                        }

                        if (looksZero || claimClickable) {
                            System.out.println("=== TIMER ZERO OR BUTTON ENABLED - Attempting to claim ===");
                            if (claimButtonEl != null) {
                                try {
                                    web.scrollToElement(claimButtonEl);
                                    web.takeScreenshot("monitor_before_claim.png");
                                    web.clickElement(claimButtonEl);
                                    Thread.sleep(500);
                                    web.takeScreenshot("monitor_after_claim.png");
                                } catch (Exception clickErr) {
                                    System.out.println("CLAIM_CLICK_ERROR: " + clickErr.getMessage());
                                }

                                // Handle confirmation dialog: click Yes
                                try {
                                    List<WebElement> dialogs = web.findElementsByXPath(config.getConfirmationDialogXPath());
                                    if (!dialogs.isEmpty()) {
                                        List<WebElement> yesBtns = web.findElementsByXPath(config.getYesButtonXPath());
                                        if (!yesBtns.isEmpty()) {
                                            WebElement yes = yesBtns.get(0);
                                            if (yes.isDisplayed() && yes.isEnabled()) {
                                                web.scrollToElement(yes);
                                                web.takeScreenshot("monitor_before_yes.png");
                                                web.clickElement(yes);
                                                Thread.sleep(500);
                                                web.takeScreenshot("monitor_after_yes.png");
                                                System.out.println("=== YES clicked to confirm claim ===");
                                            }
                                        }
                                    }
                                } catch (Exception dlgErr) {
                                    System.out.println("CONFIRMATION_DIALOG_ERROR: " + dlgErr.getMessage());
                                }

                                // After attempt, keep monitoring; do not exit automatically
                            }
                        }
                    }
                } catch (Exception e) {
                    System.out.println("[" + LocalDateTime.now().format(fmt) + "] CURRENT_TIMER=ERROR: " + e.getMessage());
                    taskCount++;
                    if (taskCount % TASK_COUNT_INTERVAL == 0) {
                        System.out.println("=== " + taskCount + " TASKS COMPLETED - Error handling ===");
                    }
                }
                // Dynamic polling interval: 15s normally, 0.5s when under 5 minutes
                int sleepMs = PRINT_INTERVAL_SECONDS * 1000;
                try {
                    List<WebElement> timersNow = web.findElementsByXPath(config.getTimerElementXPath());
                    String t = timersNow.isEmpty() ? "" : timersNow.get(0).getText();
                    int remaining = parseRemainingSeconds(t);
                    if (remaining > 0 && remaining <= FAST_POLL_THRESHOLD_SECONDS) {
                        sleepMs = FAST_POLL_INTERVAL_MS;
                    }
                } catch (Exception ignore) {
                    // Keep default sleep on errors
                }
                Thread.sleep(sleepMs);
            }
        } catch (InterruptedException ie) {
            // Exit gracefully on interrupt
        } catch (Exception e) {
            System.out.println("SETUP_ERROR: " + e.getMessage());
        } finally {
            // Intentionally do not close the driver in the loop; rely on external stop
        }
    }

    private static int parseRemainingSeconds(String timerText) {
        if (timerText == null) return -1;
        Matcher m = HMS_PATTERN.matcher(timerText);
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
}


