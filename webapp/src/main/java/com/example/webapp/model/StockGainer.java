package com.example.webapp.model;

import java.time.LocalDateTime;

/**
 * Model class representing a top gaining stock
 */
public class StockGainer {
    private String symbol;
    private String company;
    private double price;
    private double percentChange;
    private int volume;
    private String source;
    private LocalDateTime analysisDate;
    private String robinhoodUrl;
    private String schwabUrl;

    // Constructors
    public StockGainer() {
        this.analysisDate = LocalDateTime.now();
    }

    public StockGainer(String symbol, String company) {
        this();
        this.symbol = symbol;
        this.company = company;
        this.robinhoodUrl = "https://robinhood.com/stocks/" + symbol.toUpperCase();
        this.schwabUrl = "https://client.schwab.com/app/research/#/stocks/" + symbol.toUpperCase();
    }

    // Getters and Setters
    public String getSymbol() {
        return symbol;
    }

    public void setSymbol(String symbol) {
        this.symbol = symbol;
        this.robinhoodUrl = "https://robinhood.com/stocks/" + symbol.toUpperCase();
        this.schwabUrl = "https://client.schwab.com/app/research/#/stocks/" + symbol.toUpperCase();
    }

    public String getCompany() {
        return company;
    }

    public void setCompany(String company) {
        this.company = company;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public double getPercentChange() {
        return percentChange;
    }

    public void setPercentChange(double percentChange) {
        this.percentChange = percentChange;
    }

    public int getVolume() {
        return volume;
    }

    public void setVolume(int volume) {
        this.volume = volume;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public LocalDateTime getAnalysisDate() {
        return analysisDate;
    }

    public void setAnalysisDate(LocalDateTime analysisDate) {
        this.analysisDate = analysisDate;
    }

    public String getRobinhoodUrl() {
        return robinhoodUrl;
    }

    public void setRobinhoodUrl(String robinhoodUrl) {
        this.robinhoodUrl = robinhoodUrl;
    }

    public String getSchwabUrl() {
        return schwabUrl;
    }

    public void setSchwabUrl(String schwabUrl) {
        this.schwabUrl = schwabUrl;
    }

    /**
     * Get formatted price string
     */
    public String getFormattedPrice() {
        return String.format("$%.2f", price);
    }

    /**
     * Get formatted percentage change
     */
    public String getFormattedPercentChange() {
        return String.format("%+.2f%%", percentChange);
    }

    /**
     * Get formatted volume
     */
    public String getFormattedVolume() {
        if (volume >= 1_000_000) {
            return String.format("%.1fM", volume / 1_000_000.0);
        } else if (volume >= 1_000) {
            return String.format("%.1fK", volume / 1_000.0);
        } else {
            return String.valueOf(volume);
        }
    }

    /**
     * Get color class for percentage change
     */
    public String getChangeColorClass() {
        return percentChange >= 0 ? "text-success" : "text-danger";
    }

    /**
     * Get icon for percentage change
     */
    public String getChangeIcon() {
        return percentChange >= 0 ? "📈" : "📉";
    }

    @Override
    public String toString() {
        return String.format("%s (%s) - %s %s",
                symbol, company, getFormattedPrice(), getFormattedPercentChange());
    }
}
