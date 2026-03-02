package com.example.webapp.model;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Model class representing an options analysis result from AI
 */
public class OptionsAnalysisResult {
    private String recommendation; // CALL or PUT
    private String symbol;
    private String companyName;
    private String reasoning;
    private double strikePrice;
    private String expirationDate;
    private double currentStockPrice;
    private double optionPrice;
    private int contractsAffordable;
    private double totalInvestment;
    private double potentialReturn;
    private double potentialReturnPercent;
    private List<String> riskFactors;
    private List<String> catalysts;
    private String confidence; // HIGH, MEDIUM, LOW
    private String marketAnalysis;
    private String disclaimer;
    private LocalDateTime analysisDate;
    private double budget;
    private int timeHorizonMonths;
    private String source;

    // Constructors
    public OptionsAnalysisResult() {
        this.analysisDate = LocalDateTime.now();
    }

    // Getters and Setters
    public String getRecommendation() {
        return recommendation;
    }

    public void setRecommendation(String recommendation) {
        this.recommendation = recommendation;
    }

    public String getSymbol() {
        return symbol;
    }

    public void setSymbol(String symbol) {
        this.symbol = symbol;
    }

    public String getCompanyName() {
        return companyName;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public String getReasoning() {
        return reasoning;
    }

    public void setReasoning(String reasoning) {
        this.reasoning = reasoning;
    }

    public double getStrikePrice() {
        return strikePrice;
    }

    public void setStrikePrice(double strikePrice) {
        this.strikePrice = strikePrice;
    }

    public String getExpirationDate() {
        return expirationDate;
    }

    public void setExpirationDate(String expirationDate) {
        this.expirationDate = expirationDate;
    }

    public double getCurrentStockPrice() {
        return currentStockPrice;
    }

    public void setCurrentStockPrice(double currentStockPrice) {
        this.currentStockPrice = currentStockPrice;
    }

    public double getOptionPrice() {
        return optionPrice;
    }

    public void setOptionPrice(double optionPrice) {
        this.optionPrice = optionPrice;
    }

    public int getContractsAffordable() {
        return contractsAffordable;
    }

    public void setContractsAffordable(int contractsAffordable) {
        this.contractsAffordable = contractsAffordable;
    }

    public double getTotalInvestment() {
        return totalInvestment;
    }

    public void setTotalInvestment(double totalInvestment) {
        this.totalInvestment = totalInvestment;
    }

    public double getPotentialReturn() {
        return potentialReturn;
    }

    public void setPotentialReturn(double potentialReturn) {
        this.potentialReturn = potentialReturn;
    }

    public double getPotentialReturnPercent() {
        return potentialReturnPercent;
    }

    public void setPotentialReturnPercent(double potentialReturnPercent) {
        this.potentialReturnPercent = potentialReturnPercent;
    }

    public List<String> getRiskFactors() {
        return riskFactors;
    }

    public void setRiskFactors(List<String> riskFactors) {
        this.riskFactors = riskFactors;
    }

    public List<String> getCatalysts() {
        return catalysts;
    }

    public void setCatalysts(List<String> catalysts) {
        this.catalysts = catalysts;
    }

    public String getConfidence() {
        return confidence;
    }

    public void setConfidence(String confidence) {
        this.confidence = confidence;
    }

    public String getMarketAnalysis() {
        return marketAnalysis;
    }

    public void setMarketAnalysis(String marketAnalysis) {
        this.marketAnalysis = marketAnalysis;
    }

    public String getDisclaimer() {
        return disclaimer;
    }

    public void setDisclaimer(String disclaimer) {
        this.disclaimer = disclaimer;
    }

    public LocalDateTime getAnalysisDate() {
        return analysisDate;
    }

    public void setAnalysisDate(LocalDateTime analysisDate) {
        this.analysisDate = analysisDate;
    }

    public double getBudget() {
        return budget;
    }

    public void setBudget(double budget) {
        this.budget = budget;
    }

    public int getTimeHorizonMonths() {
        return timeHorizonMonths;
    }

    public void setTimeHorizonMonths(int timeHorizonMonths) {
        this.timeHorizonMonths = timeHorizonMonths;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    // Helper methods
    public String getFormattedTotalInvestment() {
        return String.format("$%.2f", totalInvestment);
    }

    public String getFormattedPotentialReturn() {
        return String.format("$%.2f", potentialReturn);
    }

    public String getFormattedPotentialReturnPercent() {
        return String.format("%.1f%%", potentialReturnPercent);
    }

    public String getFormattedOptionPrice() {
        return String.format("$%.2f", optionPrice);
    }

    public String getFormattedStrikePrice() {
        return String.format("$%.2f", strikePrice);
    }

    public String getFormattedCurrentStockPrice() {
        return String.format("$%.2f", currentStockPrice);
    }

    public String getRecommendationColor() {
        return "CALL".equals(recommendation) ? "text-success" : "text-danger";
    }

    public String getRecommendationIcon() {
        return "CALL".equals(recommendation) ? "📈" : "📉";
    }

    public String getConfidenceColor() {
        switch (confidence) {
            case "HIGH": return "text-success";
            case "MEDIUM": return "text-warning";
            case "LOW": return "text-danger";
            default: return "text-muted";
        }
    }

    public String getConfidenceBadge() {
        switch (confidence) {
            case "HIGH": return "badge bg-success";
            case "MEDIUM": return "badge bg-warning";
            case "LOW": return "badge bg-danger";
            default: return "badge bg-secondary";
        }
    }

    @Override
    public String toString() {
        return String.format("%s %s %s - Strike: %s, Exp: %s, Potential: %s",
                getRecommendationIcon(), symbol, companyName, 
                getFormattedStrikePrice(), expirationDate, getFormattedPotentialReturnPercent());
    }
}




