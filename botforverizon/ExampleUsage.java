import com.verizon.bot.TicketingBot;
import com.verizon.bot.config.BotConfig;
import com.verizon.bot.model.TicketSelection;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;

/**
 * Example usage of the Ticketing Bot
 * This demonstrates how to use the bot programmatically
 */
public class ExampleUsage {
    
    public static void main(String[] args) {
        try {
            // Example 1: Using default configuration
            System.out.println("=== Example 1: Default Configuration ===");
            runWithDefaultConfig();
            
            // Example 2: Custom configuration
            System.out.println("\n=== Example 2: Custom Configuration ===");
            runWithCustomConfig();
            
            // Example 3: Ticket selection logic
            System.out.println("\n=== Example 3: Ticket Selection Logic ===");
            demonstrateTicketSelection();
            
        } catch (Exception e) {
            System.err.println("Error running examples: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * Example using default configuration from properties file
     */
    private static void runWithDefaultConfig() {
        try {
            BotConfig config = BotConfig.loadFromProperties();
            TicketingBot bot = new TicketingBot(config);
            
            System.out.println("Bot configured with:");
            System.out.println("- Website: " + config.getBaseUrl());
            System.out.println("- Event: " + config.getEventName());
            System.out.println("- Max Price: $" + config.getMaxPrice());
            System.out.println("- Quantity: " + config.getQuantity());
            
            // Uncomment to actually run the bot
            // bot.run();
            
        } catch (Exception e) {
            System.err.println("Error with default config: " + e.getMessage());
        }
    }
    
    /**
     * Example using custom configuration
     */
    private static void runWithCustomConfig() {
        try {
            // Create custom configuration
            BotConfig config = new BotConfig();
            config.setBaseUrl("https://example-tickets.com");
            config.setEventName("Rock Concert 2024");
            config.setPreferredDate("2024-12-25");
            config.setMaxPrice(300);
            config.setMinPrice(50);
            config.setQuantity(2);
            config.setPreferredSection("Orchestra");
            config.setBrowserType("chrome");
            config.setHeadless(false);
            
            TicketingBot bot = new TicketingBot(config);
            
            System.out.println("Custom bot configured with:");
            System.out.println("- Website: " + config.getBaseUrl());
            System.out.println("- Event: " + config.getEventName());
            System.out.println("- Date: " + config.getPreferredDate());
            System.out.println("- Price Range: $" + config.getMinPrice() + " - $" + config.getMaxPrice());
            System.out.println("- Section: " + config.getPreferredSection());
            System.out.println("- Browser: " + config.getBrowserType() + (config.isHeadless() ? " (headless)" : ""));
            
            // Uncomment to actually run the bot
            // bot.run();
            
        } catch (Exception e) {
            System.err.println("Error with custom config: " + e.getMessage());
        }
    }
    
    /**
     * Example demonstrating ticket selection logic
     */
    private static void demonstrateTicketSelection() {
        // Create sample tickets
        List<TicketSelection> tickets = Arrays.asList(
            createSampleTicket("Concert A", "Orchestra", new BigDecimal("200"), true),
            createSampleTicket("Concert A", "Balcony", new BigDecimal("100"), true),
            createSampleTicket("Concert A", "VIP", new BigDecimal("500"), true),
            createSampleTicket("Concert A", "Orchestra", new BigDecimal("150"), false) // Sold out
        );
        
        System.out.println("Available tickets:");
        for (TicketSelection ticket : tickets) {
            if (ticket.isAvailable()) {
                double score = ticket.calculateScore(300, "Orchestra");
                System.out.printf("- %s (%s): $%s - Score: %.1f%n", 
                    ticket.getEventName(), ticket.getSection(), 
                    ticket.getPrice(), score);
            }
        }
        
        // Find best ticket
        TicketSelection bestTicket = tickets.stream()
            .filter(TicketSelection::isAvailable)
            .max((t1, t2) -> Double.compare(
                t1.calculateScore(300, "Orchestra"),
                t2.calculateScore(300, "Orchestra")
            ))
            .orElse(null);
        
        if (bestTicket != null) {
            System.out.println("\nBest ticket selected: " + bestTicket);
        } else {
            System.out.println("\nNo suitable tickets found");
        }
    }
    
    /**
     * Create a sample ticket for demonstration
     */
    private static TicketSelection createSampleTicket(String event, String section, 
                                                    BigDecimal price, boolean available) {
        TicketSelection ticket = new TicketSelection();
        ticket.setEventName(event);
        ticket.setSection(section);
        ticket.setPrice(price);
        ticket.setAvailable(available);
        ticket.setEventDate(LocalDateTime.now().plusDays(30));
        ticket.setVenue("Sample Venue");
        ticket.setTicketType("General");
        ticket.setQuantity(1);
        return ticket;
    }
}
