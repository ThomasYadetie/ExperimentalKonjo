package com.example.webapp.controller;

import com.example.webapp.model.OptionsAnalysisResult;
import com.example.webapp.model.StockRecommendation;
import com.example.webapp.service.OptionsAnalysisService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Controller for handling Options Analysis API requests
 */
@RestController
@RequestMapping("/api")
public class OptionsApiController {

    @Autowired
    private OptionsAnalysisService optionsAnalysisService;

    /**
     * Generate stock recommendations using Google Gemini Pro
     * Returns 3-5 stock recommendations with Robinhood links
     */
    @PostMapping("/analyze-options")
    public ResponseEntity<List<StockRecommendation>> analyzeOptions(
            @RequestParam(defaultValue = "1000") double budget,
            @RequestParam(defaultValue = "3") int timeHorizonMonths) throws Exception {
        List<StockRecommendation> recommendations = optionsAnalysisService.analyzeStockRecommendations(budget,
                timeHorizonMonths);
        return ResponseEntity.ok(recommendations);
    }

    /**
     * Get market data for a specific symbol
     */
    @GetMapping("/options/market-data/{symbol}")
    public ResponseEntity<Map<String, Object>> getOptionsMarketData(@PathVariable String symbol) throws Exception {
        Map<String, Object> marketData = optionsAnalysisService.getMarketData(symbol);
        return ResponseEntity.ok(marketData);
    }

    /**
     * Get sample options analysis for demo
     */
    @GetMapping("/options/sample-analysis")
    public ResponseEntity<OptionsAnalysisResult> getSampleOptionsAnalysis() throws Exception {
        OptionsAnalysisResult result = optionsAnalysisService.analyzeOptionsTrade(1000, 3);
        return ResponseEntity.ok(result);
    }
}
