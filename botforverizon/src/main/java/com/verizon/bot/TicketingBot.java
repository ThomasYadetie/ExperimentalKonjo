package com.verizon.bot;

import com.verizon.bot.config.BotConfig;
import com.verizon.bot.model.TicketSelection;
import com.verizon.bot.service.AutomationService;
import com.verizon.bot.service.WebDriverService;
import com.verizon.bot.util.LoggerUtil;
import org.slf4j.Logger;

import java.util.List;

/**
 * Main ticketing automation bot class
 * Automates user journey on ticketing websites using web scraping,
 * XPath element manipulation, and JavaScript execution
 */
public class TicketingBot {
    
    private static final Logger logger = LoggerUtil.getLogger(TicketingBot.class);
    
    private final BotConfig config;
    private final WebDriverService webDriverService;
    private final AutomationService automationService;
    
    public TicketingBot(BotConfig config) {
        this.config = config;
        this.webDriverService = new WebDriverService(config);
        this.automationService = new AutomationService(webDriverService, config);
    }
    
    /**
     * Main method to run the ticketing bot
     */
    public static void main(String[] args) {
        try {
            BotConfig config = BotConfig.loadFromProperties();
            TicketingBot bot = new TicketingBot(config);
            
            logger.info("Starting Ticketing Bot...");
            bot.run();
            
        } catch (Exception e) {
            logger.error("Failed to start Ticketing Bot", e);
            System.exit(1);
        }
    }
    
    /**
     * Execute the complete ticketing automation process
     */
    public void run() {
        try {
            logger.info("Initializing web driver...");
            webDriverService.initialize();
            
            logger.info("Navigating to ticketing website...");
            automationService.navigateToWebsite();
            
            logger.info("Searching for available tickets...");
            List<TicketSelection> availableTickets = automationService.searchForTickets();
            
            if (availableTickets.isEmpty()) {
                logger.warn("No tickets found matching criteria");
                return;
            }
            
            logger.info("Found {} available tickets", availableTickets.size());
            
            // Select the best ticket based on criteria
            TicketSelection selectedTicket = automationService.selectBestTicket(availableTickets);
            logger.info("Selected ticket: {}", selectedTicket);
            
            logger.info("Adding ticket to cart...");
            automationService.addTicketToCart(selectedTicket);
            
            logger.info("Proceeding to checkout...");
            automationService.proceedToCheckout();
            
            logger.info("Filling checkout form...");
            automationService.fillCheckoutForm();
            
            logger.info("Completing purchase...");
            automationService.completePurchase();
            
            logger.info("Ticketing automation completed successfully!");
            
        } catch (Exception e) {
            logger.error("Error during ticketing automation", e);
            throw new RuntimeException("Automation failed", e);
        } finally {
            logger.info("Cleaning up resources...");
            webDriverService.cleanup();
        }
    }
    
    /**
     * Get the current automation status
     */
    public String getStatus() {
        return automationService.getCurrentStatus();
    }
    
    /**
     * Stop the automation process
     */
    public void stop() {
        logger.info("Stopping ticketing bot...");
        webDriverService.cleanup();
    }
}
