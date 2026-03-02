package com.example.webapp.model;

/**
 * Model class representing a stock recommendation with Robinhood link
 */
public class StockRecommendation {
    private String symbol;
    private String companyName;
    private String robinhoodLink;

    // Constructors
    public StockRecommendation() {
    }

    public StockRecommendation(String symbol, String companyName) {
        this.symbol = symbol;
        this.companyName = companyName;
        this.robinhoodLink = "https://robinhood.com/stocks/" + symbol;
    }

    // Getters and Setters
    public String getSymbol() {
        return symbol;
    }

    public void setSymbol(String symbol) {
        this.symbol = symbol;
        // Auto-generate Robinhood link when symbol is set
        if (symbol != null && !symbol.isEmpty()) {
            this.robinhoodLink = "https://robinhood.com/stocks/" + symbol;
        }
    }

    public String getCompanyName() {
        return companyName;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public String getRobinhoodLink() {
        return robinhoodLink;
    }

    public void setRobinhoodLink(String robinhoodLink) {
        this.robinhoodLink = robinhoodLink;
    }

    @Override
    public String toString() {
        return String.format("StockRecommendation{symbol='%s', companyName='%s', robinhoodLink='%s'}", 
                symbol, companyName, robinhoodLink);
    }
}

