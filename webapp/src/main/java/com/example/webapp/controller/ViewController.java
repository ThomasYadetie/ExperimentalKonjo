package com.example.webapp.controller;

import com.example.webapp.model.StockAnalysis;
import com.example.webapp.service.StockAnalysisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

/**
 * Controller for handling HTML view rendering
 */
@Controller
public class ViewController {

    @Autowired
    private StockAnalysisService stockAnalysisService;

    /**
     * Display the stock analysis form
     */
    @GetMapping("/stock-analysis")
    public String stockAnalysisForm(Model model) {
        model.addAttribute("title", "Stock Analysis");
        model.addAttribute("message", "Analyze stocks from website content");
        return "stock-analysis";
    }

    /**
     * Handle single stock analysis request (Form Submission)
     */
    @PostMapping("/analyze-stock")
    public String analyzeStock(@RequestParam String url, 
                              @RequestParam String symbol, 
                              Model model) {
        try {
            StockAnalysis analysis = stockAnalysisService.analyzeStockFromUrl(url, symbol.toUpperCase());
            model.addAttribute("analysis", analysis);
            model.addAttribute("title", "Stock Analysis Results");
            model.addAttribute("message", "Analysis completed for " + symbol.toUpperCase());
            return "stock-results";
        } catch (Exception e) {
            model.addAttribute("error", "Error analyzing stock: " + e.getMessage());
            model.addAttribute("title", "Stock Analysis Error");
            return "stock-analysis";
        }
    }

    /**
     * Handle multiple stock analysis request (Form Submission)
     */
    @PostMapping("/analyze-multiple-stocks")
    public String analyzeMultipleStocks(@RequestParam String url, Model model) {
        try {
            List<StockAnalysis> analyses = stockAnalysisService.analyzeMultipleStocksFromUrl(url);
            model.addAttribute("analyses", analyses);
            model.addAttribute("title", "Multiple Stock Analysis Results");
            model.addAttribute("message", "Found and analyzed " + analyses.size() + " stocks");
            return "multiple-stock-results";
        } catch (Exception e) {
            model.addAttribute("error", "Error analyzing stocks: " + e.getMessage());
            model.addAttribute("title", "Stock Analysis Error");
            return "stock-analysis";
        }
    }

    /**
     * Display stock analysis dashboard
     */
    @GetMapping("/stock-dashboard")
    public String stockDashboard(Model model) {
        model.addAttribute("title", "Stock Analysis Dashboard");
        model.addAttribute("message", "Monitor and analyze stock performance");
        return "stock-dashboard";
    }

    /**
     * Display the top gainers page
     */
    @GetMapping("/top-gainers")
    public String topGainersPage(Model model) {
        model.addAttribute("title", "Top Gainers");
        model.addAttribute("message", "Find and analyze today's top gaining stocks");
        
        // Predefined data sources
        List<String> dataSources = List.of(
            "Yahoo Finance - https://finance.yahoo.com/gainers",
            "MarketWatch - https://www.marketwatch.com/tools/screener/stock",
            "CNBC - https://www.cnbc.com/us-market-movers/",
            "Bloomberg - https://www.bloomberg.com/markets/stocks",
            "Custom URL"
        );
        model.addAttribute("dataSources", dataSources);
        
        return "top-gainers";
    }

    /**
     * Enhanced top gainers page with real-time data
     */
    @GetMapping("/realtime-gainers")
    public String realTimeGainersPage(Model model) {
        model.addAttribute("title", "Real-Time Top Gainers");
        model.addAttribute("message", "Live stock data with advanced filtering and sorting");
        return "realtime-gainers";
    }

    /**
     * AI-Powered detailed analysis chat page
     */
    @GetMapping("/detailed-analysis")
    public String detailedAnalysisPage(Model model) {
        model.addAttribute("title", "TradingView-Powered AI Analysis");
        model.addAttribute("message", "Professional-grade stock analysis with TradingView integration");
        return "detailed-analysis";
    }

    /**
     * Display the options analysis page
     */
    @GetMapping("/options-analysis")
    public String optionsAnalysisPage(Model model) {
        model.addAttribute("title", "AI Options Analysis");
        model.addAttribute("message", "Get AI-powered options trade recommendations using Google Gemini Pro");
        return "options-analysis";
    }
}
