package com.example.webapp.model;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * Model class representing stock analysis results
 */
public class StockAnalysis {
    private String symbol;
    private String companyName;
    private double currentPrice;
    private double changePercent;
    private String recommendation; // BUY, SELL, HOLD
    private double confidenceScore;
    private List<String> positiveFactors;
    private List<String> negativeFactors;
    private Map<String, Double> sentimentScores;
    private LocalDateTime analysisDate;
    private String sourceUrl;
    private String analysisSummary;

    // Constructors
    public StockAnalysis() {
        this.analysisDate = LocalDateTime.now();
    }

    public StockAnalysis(String symbol, String companyName) {
        this();
        this.symbol = symbol;
        this.companyName = companyName;
    }

    // Getters and Setters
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

    public double getCurrentPrice() {
        return currentPrice;
    }

    public void setCurrentPrice(double currentPrice) {
        this.currentPrice = currentPrice;
    }

    public double getChangePercent() {
        return changePercent;
    }

    public void setChangePercent(double changePercent) {
        this.changePercent = changePercent;
    }

    public String getRecommendation() {
        return recommendation;
    }

    public void setRecommendation(String recommendation) {
        this.recommendation = recommendation;
    }

    public double getConfidenceScore() {
        return confidenceScore;
    }

    public void setConfidenceScore(double confidenceScore) {
        this.confidenceScore = confidenceScore;
    }

    public List<String> getPositiveFactors() {
        return positiveFactors;
    }

    public void setPositiveFactors(List<String> positiveFactors) {
        this.positiveFactors = positiveFactors;
    }

    public List<String> getNegativeFactors() {
        return negativeFactors;
    }

    public void setNegativeFactors(List<String> negativeFactors) {
        this.negativeFactors = negativeFactors;
    }

    public Map<String, Double> getSentimentScores() {
        return sentimentScores;
    }

    public void setSentimentScores(Map<String, Double> sentimentScores) {
        this.sentimentScores = sentimentScores;
    }

    public LocalDateTime getAnalysisDate() {
        return analysisDate;
    }

    public void setAnalysisDate(LocalDateTime analysisDate) {
        this.analysisDate = analysisDate;
    }

    public String getSourceUrl() {
        return sourceUrl;
    }

    public void setSourceUrl(String sourceUrl) {
        this.sourceUrl = sourceUrl;
    }

    public String getAnalysisSummary() {
        return analysisSummary;
    }

    public void setAnalysisSummary(String analysisSummary) {
        this.analysisSummary = analysisSummary;
    }

    /**
     * Get recommendation color for UI display
     */
    public String getRecommendationColor() {
        switch (recommendation != null ? recommendation.toUpperCase() : "") {
            case "BUY":
                return "success";
            case "SELL":
                return "danger";
            case "HOLD":
                return "warning";
            default:
                return "secondary";
        }
    }

    /**
     * Get change color based on percentage
     */
    public String getChangeColor() {
        return changePercent >= 0 ? "success" : "danger";
    }

    /**
     * Get change icon based on percentage
     */
    public String getChangeIcon() {
        return changePercent >= 0 ? "↗️" : "↘️";
    }
}
