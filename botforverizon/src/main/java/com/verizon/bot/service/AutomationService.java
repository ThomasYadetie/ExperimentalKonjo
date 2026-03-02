package com.verizon.bot.service;

import com.verizon.bot.config.BotConfig;
import com.verizon.bot.model.TicketSelection;
import com.verizon.bot.util.LoggerUtil;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.slf4j.Logger;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Service class for automating ticketing website interactions
 * Handles navigation, ticket search, selection, and checkout process
 */
public class AutomationService {
    
    private static final Logger logger = LoggerUtil.getLogger(AutomationService.class);
    
    private final WebDriverService webDriverService;
    private final BotConfig config;
    private String currentStatus;
    
    public AutomationService(WebDriverService webDriverService, BotConfig config) {
        this.webDriverService = webDriverService;
        this.config = config;
        this.currentStatus = "Initialized";
    }
    
    /**
     * Navigate to the ticketing website
     */
    public void navigateToWebsite() {
        try {
            currentStatus = "Navigating to website";
            logger.info("Navigating to ticketing website: {}", config.getBaseUrl());
            webDriverService.navigateTo(config.getBaseUrl());
            
            // Wait for page to load and take screenshot
            webDriverService.waitForPageLoad();
            webDriverService.takeScreenshot("01_website_loaded.png");
            
            currentStatus = "Website loaded successfully";
            logger.info("Successfully navigated to ticketing website");
            
        } catch (Exception e) {
            currentStatus = "Failed to navigate to website";
            logger.error("Failed to navigate to website", e);
            throw new RuntimeException("Website navigation failed", e);
        }
    }
    
    /**
     * Search for available tickets based on criteria
     */
    public List<TicketSelection> searchForTickets() {
        try {
            currentStatus = "Searching for tickets";
            logger.info("Searching for tickets with criteria: event={}, date={}, maxPrice={}", 
                       config.getEventName(), config.getPreferredDate(), config.getMaxPrice());
            
            // Navigate to search page
            webDriverService.navigateTo(config.getSearchUrl());
            webDriverService.takeScreenshot("02_search_page.png");
            
            // Fill search form
            fillSearchForm();
            
            // Execute search
            executeSearch();
            
            // Wait for results and parse tickets
            List<TicketSelection> tickets = parseTicketResults();
            
            currentStatus = "Found " + tickets.size() + " tickets";
            logger.info("Found {} available tickets", tickets.size());
            
            return tickets;
            
        } catch (Exception e) {
            currentStatus = "Failed to search for tickets";
            logger.error("Failed to search for tickets", e);
            throw new RuntimeException("Ticket search failed", e);
        }
    }
    
    /**
     * Fill the search form with user criteria
     */
    private void fillSearchForm() {
        try {
            logger.info("Filling search form...");
            
            // Fill event name if provided
            if (config.getEventName() != null && !config.getEventName().isEmpty()) {
                fillInputField("//input[@name='event' or @id='event' or contains(@placeholder, 'event')]", 
                              config.getEventName());
            }
            
            // Fill date if provided
            if (config.getPreferredDate() != null && !config.getPreferredDate().isEmpty()) {
                fillInputField("//input[@name='date' or @id='date' or contains(@placeholder, 'date')]", 
                              config.getPreferredDate());
            }
            
            // Fill quantity
            fillInputField("//input[@name='quantity' or @id='quantity' or contains(@placeholder, 'quantity')]", 
                          String.valueOf(config.getQuantity()));
            
            webDriverService.takeScreenshot("03_search_form_filled.png");
            
        } catch (Exception e) {
            logger.error("Failed to fill search form", e);
            throw new RuntimeException("Search form filling failed", e);
        }
    }
    
    /**
     * Fill input field by XPath
     */
    private void fillInputField(String xpath, String value) {
        try {
            WebElement input = webDriverService.findElementByXPath(xpath);
            input.clear();
            input.sendKeys(value);
            logger.debug("Filled field {} with value: {}", xpath, value);
        } catch (Exception e) {
            logger.warn("Could not fill field {} with value: {}", xpath, value, e);
        }
    }
    
    /**
     * Execute the search
     */
    private void executeSearch() {
        try {
            logger.info("Executing search...");
            
            // Try to find and click search button
            WebElement searchButton = webDriverService.findElementByXPath(config.getSearchButtonXPath());
            webDriverService.clickElement(searchButton);
            
            // Wait for results to load
            Thread.sleep(3000);
            webDriverService.waitForPageLoad();
            webDriverService.takeScreenshot("04_search_results.png");
            
            logger.info("Search executed successfully");
            
        } catch (Exception e) {
            logger.error("Failed to execute search", e);
            throw new RuntimeException("Search execution failed", e);
        }
    }
    
    /**
     * Parse ticket results from the page
     */
    private List<TicketSelection> parseTicketResults() {
        List<TicketSelection> tickets = new ArrayList<>();
        
        try {
            logger.info("Parsing ticket results...");
            
            // Find all ticket elements
            List<WebElement> ticketElements = webDriverService.findElementsByXPath(config.getTicketListXPath());
            logger.info("Found {} ticket elements on page", ticketElements.size());
            
            for (int i = 0; i < ticketElements.size(); i++) {
                try {
                    WebElement ticketElement = ticketElements.get(i);
                    TicketSelection ticket = parseTicketElement(ticketElement, i);
                    
                    if (ticket != null && ticket.isAvailable()) {
                        tickets.add(ticket);
                        logger.debug("Parsed ticket: {}", ticket);
                    }
                    
                } catch (Exception e) {
                    logger.warn("Failed to parse ticket element {}", i, e);
                }
            }
            
            logger.info("Successfully parsed {} available tickets", tickets.size());
            
        } catch (Exception e) {
            logger.error("Failed to parse ticket results", e);
            throw new RuntimeException("Ticket parsing failed", e);
        }
        
        return tickets;
    }
    
    /**
     * Parse individual ticket element
     */
    private TicketSelection parseTicketElement(WebElement ticketElement, int index) {
        try {
            TicketSelection ticket = new TicketSelection();
            
            // Extract ticket information using various selectors
            ticket.setEventName(extractText(ticketElement, ".//h3 | .//h2 | .//div[contains(@class, 'event')]"));
            ticket.setSection(extractText(ticketElement, ".//span[contains(@class, 'section')] | .//div[contains(@class, 'section')]"));
            ticket.setRow(extractText(ticketElement, ".//span[contains(@class, 'row')] | .//div[contains(@class, 'row')]"));
            ticket.setSeat(extractText(ticketElement, ".//span[contains(@class, 'seat')] | .//div[contains(@class, 'seat')]"));
            ticket.setVenue(extractText(ticketElement, ".//span[contains(@class, 'venue')] | .//div[contains(@class, 'venue')]"));
            ticket.setTicketType(extractText(ticketElement, ".//span[contains(@class, 'type')] | .//div[contains(@class, 'type')]"));
            
            // Extract price
            String priceText = extractText(ticketElement, ".//span[contains(@class, 'price')] | .//div[contains(@class, 'price')] | .//*[contains(text(), '$')]");
            if (priceText != null && !priceText.isEmpty()) {
                BigDecimal price = parsePrice(priceText);
                ticket.setPrice(price);
            }
            
            // Extract date
            String dateText = extractText(ticketElement, ".//span[contains(@class, 'date')] | .//div[contains(@class, 'date')]");
            if (dateText != null && !dateText.isEmpty()) {
                LocalDateTime eventDate = parseDate(dateText);
                ticket.setEventDate(eventDate);
            }
            
            // Check availability
            ticket.setAvailable(isTicketAvailable(ticketElement));
            
            // Set XPath for later interaction
            ticket.setXpath("(" + config.getTicketListXPath() + ")[" + (index + 1) + "]");
            
            // Set default values
            ticket.setQuantity(config.getQuantity());
            ticket.setTicketId("ticket_" + index);
            
            return ticket;
            
        } catch (Exception e) {
            logger.warn("Failed to parse ticket element", e);
            return null;
        }
    }
    
    /**
     * Extract text from element using XPath
     */
    private String extractText(WebElement parent, String xpath) {
        try {
            WebElement element = parent.findElement(By.xpath(xpath));
            return element.getText().trim();
        } catch (Exception e) {
            return null;
        }
    }
    
    /**
     * Parse price from text
     */
    private BigDecimal parsePrice(String priceText) {
        try {
            // Remove currency symbols and extract number
            Pattern pattern = Pattern.compile("\\$?([\\d,]+(?:\\.\\d{2})?)");
            Matcher matcher = pattern.matcher(priceText);
            
            if (matcher.find()) {
                String priceStr = matcher.group(1).replace(",", "");
                return new BigDecimal(priceStr);
            }
        } catch (Exception e) {
            logger.warn("Failed to parse price: {}", priceText, e);
        }
        return BigDecimal.ZERO;
    }
    
    /**
     * Parse date from text
     */
    private LocalDateTime parseDate(String dateText) {
        try {
            // Try common date formats
            String[] formats = {
                "MM/dd/yyyy", "yyyy-MM-dd", "MMM dd, yyyy", 
                "dd/MM/yyyy", "MM-dd-yyyy"
            };
            
            for (String format : formats) {
                try {
                    DateTimeFormatter formatter = DateTimeFormatter.ofPattern(format);
                    return LocalDateTime.parse(dateText, formatter);
                } catch (Exception ignored) {
                    // Try next format
                }
            }
        } catch (Exception e) {
            logger.warn("Failed to parse date: {}", dateText, e);
        }
        return null;
    }
    
    /**
     * Check if ticket is available
     */
    private boolean isTicketAvailable(WebElement ticketElement) {
        try {
            // Look for availability indicators
            String className = ticketElement.getAttribute("class");
            String text = ticketElement.getText().toLowerCase();
            
            // Check for sold out indicators
            if (className.contains("sold-out") || className.contains("unavailable") ||
                text.contains("sold out") || text.contains("unavailable")) {
                return false;
            }
            
            // Check for available indicators
            if (className.contains("available") || text.contains("available")) {
                return true;
            }
            
            // Default to available if no clear indicators
            return true;
            
        } catch (Exception e) {
            logger.warn("Failed to check ticket availability", e);
            return false;
        }
    }
    
    /**
     * Select the best ticket based on criteria
     */
    public TicketSelection selectBestTicket(List<TicketSelection> tickets) {
        if (tickets.isEmpty()) {
            throw new RuntimeException("No tickets available for selection");
        }
        
        try {
            currentStatus = "Selecting best ticket";
            logger.info("Selecting best ticket from {} options", tickets.size());
            
            // Filter tickets by price range
            List<TicketSelection> filteredTickets = tickets.stream()
                .filter(ticket -> ticket.getPrice() != null)
                .filter(ticket -> ticket.getPrice().doubleValue() >= config.getMinPrice())
                .filter(ticket -> ticket.getPrice().doubleValue() <= config.getMaxPrice())
                .toList();
            
            if (filteredTickets.isEmpty()) {
                logger.warn("No tickets within price range, using all available tickets");
                filteredTickets = tickets;
            }
            
            // Calculate scores and select best ticket
            TicketSelection bestTicket = filteredTickets.stream()
                .peek(ticket -> {
                    double score = ticket.calculateScore(config.getMaxPrice(), config.getPreferredSection());
                    logger.debug("Ticket score: {} for {}", score, ticket);
                })
                .max(Comparator.comparingDouble(ticket -> 
                    ticket.calculateScore(config.getMaxPrice(), config.getPreferredSection())))
                .orElse(filteredTickets.get(0));
            
            currentStatus = "Selected ticket: " + bestTicket.getEventName();
            logger.info("Selected best ticket: {}", bestTicket);
            
            return bestTicket;
            
        } catch (Exception e) {
            currentStatus = "Failed to select ticket";
            logger.error("Failed to select best ticket", e);
            throw new RuntimeException("Ticket selection failed", e);
        }
    }
    
    /**
     * Add selected ticket to cart
     */
    public void addTicketToCart(TicketSelection ticket) {
        try {
            currentStatus = "Adding ticket to cart";
            logger.info("Adding ticket to cart: {}", ticket);
            
            // Find and click the ticket element
            WebElement ticketElement = webDriverService.findElementByXPath(ticket.getXpath());
            webDriverService.scrollToElement(ticketElement);
            webDriverService.takeScreenshot("05_ticket_selected.png");
            
            // Look for add to cart button within the ticket element
            WebElement addToCartButton = ticketElement.findElement(By.xpath(".//button[contains(@class, 'add-to-cart')] | .//a[contains(@class, 'add-to-cart')] | " + config.getAddToCartButtonXPath()));
            webDriverService.clickElement(addToCartButton);
            
            // Wait for cart update
            Thread.sleep(2000);
            webDriverService.takeScreenshot("06_ticket_added_to_cart.png");
            
            currentStatus = "Ticket added to cart successfully";
            logger.info("Successfully added ticket to cart");
            
        } catch (Exception e) {
            currentStatus = "Failed to add ticket to cart";
            logger.error("Failed to add ticket to cart", e);
            throw new RuntimeException("Add to cart failed", e);
        }
    }
    
    /**
     * Proceed to checkout
     */
    public void proceedToCheckout() {
        try {
            currentStatus = "Proceeding to checkout";
            logger.info("Proceeding to checkout...");
            
            // Navigate to checkout page
            webDriverService.navigateTo(config.getCheckoutUrl());
            webDriverService.takeScreenshot("07_checkout_page.png");
            
            currentStatus = "On checkout page";
            logger.info("Successfully navigated to checkout page");
            
        } catch (Exception e) {
            currentStatus = "Failed to proceed to checkout";
            logger.error("Failed to proceed to checkout", e);
            throw new RuntimeException("Checkout navigation failed", e);
        }
    }
    
    /**
     * Fill checkout form
     */
    public void fillCheckoutForm() {
        try {
            currentStatus = "Filling checkout form";
            logger.info("Filling checkout form...");
            
            // Fill user information
            fillInputField("//input[@name='email' or @id='email']", config.getUsername());
            fillInputField("//input[@name='firstName' or @id='firstName']", "John");
            fillInputField("//input[@name='lastName' or @id='lastName']", "Doe");
            fillInputField("//input[@name='phone' or @id='phone']", "555-123-4567");
            
            // Fill billing address
            fillInputField("//input[@name='address' or @id='address']", "123 Main St");
            fillInputField("//input[@name='city' or @id='city']", "New York");
            fillInputField("//input[@name='state' or @id='state']", "NY");
            fillInputField("//input[@name='zip' or @id='zip']", "10001");
            
            webDriverService.takeScreenshot("08_checkout_form_filled.png");
            
            currentStatus = "Checkout form filled";
            logger.info("Successfully filled checkout form");
            
        } catch (Exception e) {
            currentStatus = "Failed to fill checkout form";
            logger.error("Failed to fill checkout form", e);
            throw new RuntimeException("Checkout form filling failed", e);
        }
    }
    
    /**
     * Complete the purchase
     */
    public void completePurchase() {
        try {
            currentStatus = "Completing purchase";
            logger.info("Completing purchase...");
            
            // Find and click checkout button
            WebElement checkoutButton = webDriverService.findElementByXPath(config.getCheckoutButtonXPath());
            webDriverService.clickElement(checkoutButton);
            
            // Wait for confirmation
            Thread.sleep(3000);
            webDriverService.takeScreenshot("09_purchase_completed.png");
            
            currentStatus = "Purchase completed successfully";
            logger.info("Purchase completed successfully!");
            
        } catch (Exception e) {
            currentStatus = "Failed to complete purchase";
            logger.error("Failed to complete purchase", e);
            throw new RuntimeException("Purchase completion failed", e);
        }
    }
    
    /**
     * Get current automation status
     */
    public String getCurrentStatus() {
        return currentStatus;
    }
}
