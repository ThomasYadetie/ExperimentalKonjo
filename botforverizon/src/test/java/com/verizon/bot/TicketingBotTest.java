package com.verizon.bot;

import com.verizon.bot.config.BotConfig;
import com.verizon.bot.model.TicketSelection;
import com.verizon.bot.service.AutomationService;
import com.verizon.bot.service.WebDriverService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Test class for TicketingBot
 */
@ExtendWith(MockitoExtension.class)
class TicketingBotTest {
    
    @Mock
    private BotConfig config;
    
    @Mock
    private WebDriverService webDriverService;
    
    @Mock
    private AutomationService automationService;
    
    private TicketingBot ticketingBot;
    
    @BeforeEach
    void setUp() {
        ticketingBot = new TicketingBot(config);
    }
    
    @Test
    void testTicketSelectionScoring() {
        // Create test tickets
        TicketSelection ticket1 = createTestTicket("Concert A", "Orchestra", new BigDecimal("200"), true);
        TicketSelection ticket2 = createTestTicket("Concert A", "Balcony", new BigDecimal("100"), true);
        TicketSelection ticket3 = createTestTicket("Concert A", "Orchestra", new BigDecimal("300"), true);
        
        // Test scoring with different criteria
        double score1 = ticket1.calculateScore(500, "Orchestra");
        double score2 = ticket2.calculateScore(500, "Orchestra");
        double score3 = ticket3.calculateScore(500, "Orchestra");
        
        // Orchestra section should score higher than balcony
        assertTrue(score1 > score2);
        assertTrue(score3 > score2);
        
        // Lower price should score higher
        assertTrue(score2 > score3);
    }
    
    @Test
    void testTicketSelectionWithUnavailableTickets() {
        // Create mix of available and unavailable tickets
        TicketSelection availableTicket = createTestTicket("Concert A", "Orchestra", new BigDecimal("200"), true);
        TicketSelection unavailableTicket = createTestTicket("Concert A", "Balcony", new BigDecimal("100"), false);
        
        List<TicketSelection> tickets = Arrays.asList(availableTicket, unavailableTicket);
        
        // Only available tickets should be considered
        long availableCount = tickets.stream()
            .filter(TicketSelection::isAvailable)
            .count();
        
        assertEquals(1, availableCount);
    }
    
    @Test
    void testConfigurationLoading() {
        // Test that configuration can be loaded with default values
        BotConfig testConfig = new BotConfig();
        
        assertNotNull(testConfig.getBaseUrl());
        assertNotNull(testConfig.getBrowserType());
        assertTrue(testConfig.getMaxPrice() > 0);
        assertTrue(testConfig.getQuantity() > 0);
    }
    
    @Test
    void testTicketParsing() {
        // Test ticket creation and property setting
        TicketSelection ticket = new TicketSelection();
        ticket.setEventName("Test Concert");
        ticket.setSection("Orchestra");
        ticket.setPrice(new BigDecimal("150.00"));
        ticket.setAvailable(true);
        
        assertEquals("Test Concert", ticket.getEventName());
        assertEquals("Orchestra", ticket.getSection());
        assertEquals(new BigDecimal("150.00"), ticket.getPrice());
        assertTrue(ticket.isAvailable());
    }
    
    @Test
    void testTicketToString() {
        TicketSelection ticket = createTestTicket("Test Event", "Section A", new BigDecimal("100"), true);
        String ticketString = ticket.toString();
        
        assertTrue(ticketString.contains("Test Event"));
        assertTrue(ticketString.contains("Section A"));
        assertTrue(ticketString.contains("100"));
    }
    
    private TicketSelection createTestTicket(String eventName, String section, BigDecimal price, boolean available) {
        TicketSelection ticket = new TicketSelection();
        ticket.setEventName(eventName);
        ticket.setSection(section);
        ticket.setPrice(price);
        ticket.setAvailable(available);
        ticket.setEventDate(LocalDateTime.now().plusDays(30));
        ticket.setVenue("Test Venue");
        ticket.setTicketType("General");
        ticket.setQuantity(1);
        return ticket;
    }
}
