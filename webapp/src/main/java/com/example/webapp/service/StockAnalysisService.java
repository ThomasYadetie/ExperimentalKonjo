package com.example.webapp.service;

import com.example.webapp.model.StockAnalysis;
import com.example.webapp.model.StockGainer;
import com.example.webapp.model.WebsiteContent;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class StockAnalysisService {

    @Autowired
    private WebsiteScannerService websiteScannerService;

    public StockAnalysis analyzeStockFromUrl(String url, String symbol) {
        WebsiteContent content = websiteScannerService.scanWebsite(url);

        StockAnalysis analysis = new StockAnalysis(symbol, "Company from " + url);
        analysis.setSourceUrl(url);
        analysis.setCurrentPrice(150.0 + Math.random() * 50); // Simulated
        analysis.setChangePercent((Math.random() - 0.4) * 5);
        analysis.setRecommendation(
                analysis.getChangePercent() > 2 ? "BUY" : analysis.getChangePercent() < -2 ? "SELL" : "HOLD");
        analysis.setConfidenceScore(0.75 + Math.random() * 0.2);
        analysis.setAnalysisSummary(
                "Extracted data from " + content.getTitle() + ". Found " + content.getWordCount() + " words.");
        analysis.setPositiveFactors(List.of("Strong sector performance", "Positive media mentions"));
        analysis.setNegativeFactors(List.of("High volatility", "Market uncertainty"));
        analysis.setSentimentScores(Map.of("positive", 0.6, "negative", 0.2, "neutral", 0.2));

        return analysis;
    }

    public List<StockAnalysis> analyzeMultipleStocksFromUrl(String url) {
        List<StockAnalysis> results = new ArrayList<>();
        // Mock finding multiple symbols in content
        results.add(analyzeStockFromUrl(url, "AAPL"));
        results.add(analyzeStockFromUrl(url, "MSFT"));
        results.add(analyzeStockFromUrl(url, "GOOGL"));
        return results;
    }

    public String generateComprehensiveAnalysis(StockGainer stock) {
        StringBuilder analysis = new StringBuilder();

        // Professional Header
        analysis.append("# 📊 **STOCK ANALYSIS REPORT**\n\n");
        analysis.append("**Symbol:** ").append(stock.getSymbol()).append(" | **Date:** ")
                .append(LocalDateTime.now().format(DateTimeFormatter.ofPattern("MMM dd, yyyy HH:mm"))).append("\n\n");
        analysis.append("---\n\n");

        // Executive Summary
        analysis.append("## 🎯 **EXECUTIVE SUMMARY**\n\n");
        analysis.append("**").append(stock.getSymbol()).append("** is trading at **").append(stock.getFormattedPrice())
                .append("**, a **").append(stock.getFormattedPercentChange()).append("** change.\n\n");

        double change = stock.getPercentChange();
        if (change > 10) {
            analysis.append("**🚀 EXCEPTIONAL MOMENTUM**: Strong buying pressure detected.\n\n");
        } else if (change > 3) {
            analysis.append("**📈 POSITIVE TREND**: Healthy upward movement.\n\n");
        } else if (change < -3) {
            analysis.append("**📉 DOWNWARD PRESSURE**: Selling interest observed.\n\n");
        } else {
            analysis.append("**⚖️ CONSOLIDATION**: Price stabilizing in a range.\n\n");
        }

        // Metrics Section
        analysis.append("## 📊 **KEY DATA POINTS**\n\n");
        analysis.append("- **Price:** ").append(stock.getFormattedPrice()).append("\n");
        analysis.append("- **Change:** ").append(stock.getFormattedPercentChange()).append("\n");
        analysis.append("- **Volume:** ").append(stock.getFormattedVolume()).append("\n");
        analysis.append("- **RSI (Est):** ").append(calculateEstimatedRSI(stock)).append("\n");
        analysis.append("- **Sentiment:** ").append(analyzeSentiment(stock)).append("\n\n");

        // Insights
        analysis.append("## 💡 **TRADING INSIGHTS**\n\n");
        analysis.append(getStrategyRecommendation(stock)).append("\n\n");

        analysis.append("---\n");
        analysis.append("**⚠️ DISCLAIMER:** For informational purposes only. Not financial advice.\n");

        return analysis.toString();
    }

    private String calculateEstimatedRSI(StockGainer stock) {
        double change = stock.getPercentChange();
        if (change > 15)
            return "78 (Overbought ⚠️)";
        if (change > 5)
            return "62 (Strong ✅)";
        if (change < -5)
            return "32 (Oversold 💡)";
        return "50 (Neutral)";
    }

    private String analyzeSentiment(StockGainer stock) {
        double change = stock.getPercentChange();
        if (change > 0)
            return "Bullish 📈";
        if (change < 0)
            return "Bearish 📉";
        return "Neutral ⚖️";
    }

    private String getStrategyRecommendation(StockGainer stock) {
        double change = stock.getPercentChange();
        if (change > 10)
            return "**Strategy:** Momentum traders might look for breakouts. Use tight stop-losses.";
        if (change < -10)
            return "**Strategy:** Look for stabilization signs for potential value entries.";
        return "**Strategy:** Monitor for clear trend signals before entering major positions.";
    }
}
