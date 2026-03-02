package com.verizon.bot.config;

import org.apache.commons.configuration2.Configuration;
import org.apache.commons.configuration2.builder.fluent.Configurations;
import org.apache.commons.configuration2.ex.ConfigurationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;

/**
 * Specialized configuration for Verizon SuperTicket automation
 */
public class VerizonConfig extends BotConfig {
    
    private static final Logger logger = LoggerFactory.getLogger(VerizonConfig.class);
    
    // Verizon-specific URLs
    private String superTicketUrl;
    private String verizonLoginUrl;
    
    // Timer and claim settings
    private int maxWaitTime;
    private int claimCheckInterval;
    private boolean enableRapidClicking;
    private int maxClaimAttempts;
           private int manualLoginWaitSeconds; // Pause to allow manual login
    
    // Verizon-specific XPath selectors
    private String timerElementXPath;
    private String claimButtonXPath;
    private String successMessageXPath;
    private String errorMessageXPath;
    
    // Confirmation dialog selectors
    private String confirmationDialogXPath;
    private String yesButtonXPath;
    private String noButtonXPath;
    
    public VerizonConfig() {
        super();
        initializeVerizonDefaults();
    }
    
    private void initializeVerizonDefaults() {
        // Verizon-specific URLs
        this.superTicketUrl = "https://www.verizon.com/digital/nsa/secure/ui/vzup/#/superTicketDetails/";
        this.verizonLoginUrl = "https://www.verizon.com/signin";
        
        // Timer and claim settings
        this.maxWaitTime = 600; // 10 minutes
        this.claimCheckInterval = 100; // Check every 100ms
        this.enableRapidClicking = true;
        this.maxClaimAttempts = 5;
               this.manualLoginWaitSeconds = 0; // disabled by default
        
        // Verizon-specific XPath selectors
        this.timerElementXPath = "//h4[@data-testid='timer-testid' or contains(normalize-space(.), 'Available in')]";
        this.claimButtonXPath = "(//*[contains(normalize-space(.), 'Try to claim') or contains(normalize-space(.), 'Try to Claim')]/ancestor-or-self::*[self::button or @role='button'])[1]";
        this.successMessageXPath = "//div[contains(text(), 'Success') or contains(text(), 'Congratulations') or contains(text(), 'Claimed')]";
        this.errorMessageXPath = "//div[contains(text(), 'Error') or contains(text(), 'Failed') or contains(text(), 'Sold Out')]";
        
        // Confirmation dialog selectors
        this.confirmationDialogXPath = "//div[contains(@class, 'modal') or contains(@class, 'dialog') or contains(@class, 'confirmation')]";
        this.yesButtonXPath = "//button[@aria-label='Yes' or contains(@class,'yes') or .//*[normalize-space(text())='Yes'] or (@role='button' and .//*[normalize-space(text())='Yes'])]";
        this.noButtonXPath = "//button[contains(text(), 'No') or contains(text(), 'Cancel') or contains(text(), 'Decline') or contains(@class, 'no') or contains(@class, 'cancel')]";
        
        // Override base URL for Verizon
        this.baseUrl = "https://www.verizon.com";
    }
    
    /**
     * Load Verizon-specific configuration from properties file
     */
    public static VerizonConfig loadFromProperties() {
        VerizonConfig config = new VerizonConfig();
        
        try {
            Configurations configs = new Configurations();
            Configuration properties = configs.properties(new File("verizon-config.properties"));
            
            // Load Verizon-specific settings
            config.superTicketUrl = properties.getString("verizon.superTicketUrl", config.superTicketUrl);
            config.verizonLoginUrl = properties.getString("verizon.loginUrl", config.verizonLoginUrl);
            
            // Load timer and claim settings
            config.maxWaitTime = properties.getInt("verizon.maxWaitTime", config.maxWaitTime);
            config.claimCheckInterval = properties.getInt("verizon.claimCheckInterval", config.claimCheckInterval);
            config.enableRapidClicking = properties.getBoolean("verizon.enableRapidClicking", config.enableRapidClicking);
            config.maxClaimAttempts = properties.getInt("verizon.maxClaimAttempts", config.maxClaimAttempts);
                   config.manualLoginWaitSeconds = properties.getInt("verizon.manualLoginWaitSeconds", config.manualLoginWaitSeconds);
            
            // Load Verizon-specific XPath selectors
            config.timerElementXPath = properties.getString("verizon.selectors.timerElement", config.timerElementXPath);
            config.claimButtonXPath = properties.getString("verizon.selectors.claimButton", config.claimButtonXPath);
            config.successMessageXPath = properties.getString("verizon.selectors.successMessage", config.successMessageXPath);
            config.errorMessageXPath = properties.getString("verizon.selectors.errorMessage", config.errorMessageXPath);
            
            // Load confirmation dialog selectors
            config.confirmationDialogXPath = properties.getString("verizon.selectors.confirmationDialog", config.confirmationDialogXPath);
            config.yesButtonXPath = properties.getString("verizon.selectors.yesButton", config.yesButtonXPath);
            config.noButtonXPath = properties.getString("verizon.selectors.noButton", config.noButtonXPath);
            
            // Load base configuration
            config.baseUrl = properties.getString("verizon.baseUrl", config.baseUrl);
            config.username = properties.getString("verizon.username", "");
            config.password = properties.getString("verizon.password", "");
            config.browserType = properties.getString("verizon.browserType", "chrome");
            config.headless = properties.getBoolean("verizon.headless", false);
            
            logger.info("Verizon configuration loaded successfully");
            
        } catch (ConfigurationException e) {
            logger.warn("Could not load verizon-config.properties, using default values", e);
        }
        
        return config;
    }
    
    // Getters for Verizon-specific properties
    public String getSuperTicketUrl() { return superTicketUrl; }
    public String getVerizonLoginUrl() { return verizonLoginUrl; }
    public int getMaxWaitTime() { return maxWaitTime; }
    public int getClaimCheckInterval() { return claimCheckInterval; }
    public boolean isEnableRapidClicking() { return enableRapidClicking; }
    public int getMaxClaimAttempts() { return maxClaimAttempts; }
           public int getManualLoginWaitSeconds() { return manualLoginWaitSeconds; }
    public String getTimerElementXPath() { return timerElementXPath; }
    public String getClaimButtonXPath() { return claimButtonXPath; }
    public String getSuccessMessageXPath() { return successMessageXPath; }
    public String getErrorMessageXPath() { return errorMessageXPath; }
    public String getConfirmationDialogXPath() { return confirmationDialogXPath; }
    public String getYesButtonXPath() { return yesButtonXPath; }
    public String getNoButtonXPath() { return noButtonXPath; }
    
    // Setters for Verizon-specific properties
    public void setSuperTicketUrl(String superTicketUrl) { this.superTicketUrl = superTicketUrl; }
    public void setVerizonLoginUrl(String verizonLoginUrl) { this.verizonLoginUrl = verizonLoginUrl; }
    public void setMaxWaitTime(int maxWaitTime) { this.maxWaitTime = maxWaitTime; }
    public void setClaimCheckInterval(int claimCheckInterval) { this.claimCheckInterval = claimCheckInterval; }
    public void setEnableRapidClicking(boolean enableRapidClicking) { this.enableRapidClicking = enableRapidClicking; }
    public void setMaxClaimAttempts(int maxClaimAttempts) { this.maxClaimAttempts = maxClaimAttempts; }
           public void setManualLoginWaitSeconds(int manualLoginWaitSeconds) { this.manualLoginWaitSeconds = manualLoginWaitSeconds; }
    public void setTimerElementXPath(String timerElementXPath) { this.timerElementXPath = timerElementXPath; }
    public void setClaimButtonXPath(String claimButtonXPath) { this.claimButtonXPath = claimButtonXPath; }
    public void setSuccessMessageXPath(String successMessageXPath) { this.successMessageXPath = successMessageXPath; }
    public void setErrorMessageXPath(String errorMessageXPath) { this.errorMessageXPath = errorMessageXPath; }
    public void setConfirmationDialogXPath(String confirmationDialogXPath) { this.confirmationDialogXPath = confirmationDialogXPath; }
    public void setYesButtonXPath(String yesButtonXPath) { this.yesButtonXPath = yesButtonXPath; }
    public void setNoButtonXPath(String noButtonXPath) { this.noButtonXPath = noButtonXPath; }
}
