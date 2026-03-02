package com.verizon.bot.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Model class representing a ticket selection
 */
public class TicketSelection {
    
    private String eventName;
    private String section;
    private String row;
    private String seat;
    private BigDecimal price;
    private LocalDateTime eventDate;
    private String venue;
    private String ticketType;
    private int quantity;
    private String ticketId;
    private boolean isAvailable;
    private String xpath;
    
    public TicketSelection() {}
    
    public TicketSelection(String eventName, String section, String row, String seat, 
                          BigDecimal price, LocalDateTime eventDate, String venue, 
                          String ticketType, int quantity, String ticketId, 
                          boolean isAvailable, String xpath) {
        this.eventName = eventName;
        this.section = section;
        this.row = row;
        this.seat = seat;
        this.price = price;
        this.eventDate = eventDate;
        this.venue = venue;
        this.ticketType = ticketType;
        this.quantity = quantity;
        this.ticketId = ticketId;
        this.isAvailable = isAvailable;
        this.xpath = xpath;
    }
    
    /**
     * Calculate the score for this ticket based on preferences
     */
    public double calculateScore(int maxPrice, String preferredSection) {
        double score = 0.0;
        
        // Price score (lower price = higher score)
        if (price != null && maxPrice > 0) {
            double priceRatio = price.doubleValue() / maxPrice;
            score += (1.0 - priceRatio) * 40; // 40% weight for price
        }
        
        // Section preference score
        if (preferredSection != null && !preferredSection.isEmpty() && 
            section != null && section.toLowerCase().contains(preferredSection.toLowerCase())) {
            score += 30; // 30% weight for section match
        }
        
        // Availability score
        if (isAvailable) {
            score += 20; // 20% weight for availability
        }
        
        // Event date score (prefer closer dates)
        if (eventDate != null) {
            long daysUntilEvent = java.time.temporal.ChronoUnit.DAYS.between(
                java.time.LocalDate.now(), eventDate.toLocalDate());
            if (daysUntilEvent >= 0) {
                score += Math.max(0, 10 - (daysUntilEvent / 7)); // 10% weight for date proximity
            }
        }
        
        return Math.max(0, Math.min(100, score));
    }
    
    @Override
    public String toString() {
        return String.format("TicketSelection{event='%s', section='%s', row='%s', seat='%s', " +
                           "price=%s, date=%s, venue='%s', type='%s', qty=%d, available=%s}",
                           eventName, section, row, seat, price, eventDate, venue, 
                           ticketType, quantity, isAvailable);
    }
    
    // Getters and Setters
    public String getEventName() { return eventName; }
    public void setEventName(String eventName) { this.eventName = eventName; }
    
    public String getSection() { return section; }
    public void setSection(String section) { this.section = section; }
    
    public String getRow() { return row; }
    public void setRow(String row) { this.row = row; }
    
    public String getSeat() { return seat; }
    public void setSeat(String seat) { this.seat = seat; }
    
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    
    public LocalDateTime getEventDate() { return eventDate; }
    public void setEventDate(LocalDateTime eventDate) { this.eventDate = eventDate; }
    
    public String getVenue() { return venue; }
    public void setVenue(String venue) { this.venue = venue; }
    
    public String getTicketType() { return ticketType; }
    public void setTicketType(String ticketType) { this.ticketType = ticketType; }
    
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    
    public String getTicketId() { return ticketId; }
    public void setTicketId(String ticketId) { this.ticketId = ticketId; }
    
    public boolean isAvailable() { return isAvailable; }
    public void setAvailable(boolean available) { isAvailable = available; }
    
    public String getXpath() { return xpath; }
    public void setXpath(String xpath) { this.xpath = xpath; }
}
