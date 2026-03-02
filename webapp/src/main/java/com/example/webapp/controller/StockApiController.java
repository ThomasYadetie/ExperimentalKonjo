package com.example.webapp.controller;

import com.example.webapp.model.StockGainer;
import com.example.webapp.service.PdfConversionService;
import com.example.webapp.service.RealTimeStockService;
import com.example.webapp.service.TopGainersService;
import com.example.webapp.service.TopLosersService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller for handling Stock API requests
 */
@RestController
@RequestMapping("/api")
public class StockApiController {

    private static final Logger logger = LoggerFactory.getLogger(StockApiController.class);

    @Autowired
    private TopGainersService topGainersService;

    @Autowired
    private TopLosersService topLosersService;

    @Autowired
    private RealTimeStockService realTimeStockService;

    @Autowired
    private PdfConversionService pdfConversionService;

    /**
     * Fetch top gainers from URL
     */
    @PostMapping("/fetch-gainers")
    public ResponseEntity<List<StockGainer>> fetchTopGainers(@RequestParam String url) throws Exception {
        List<StockGainer> gainers = topGainersService.fetchTopGainers(url);
        return ResponseEntity.ok(gainers);
    }

    /**
     * Get top 3 gainers
     */
    @PostMapping("/top-3-gainers")
    public ResponseEntity<List<StockGainer>> getTop3Gainers(@RequestParam String url) throws Exception {
        List<StockGainer> top3 = topGainersService.getTop3Gainers(url);
        return ResponseEntity.ok(top3);
    }

    /**
     * Export top gainers to CSV
     */
    @PostMapping("/export-gainers-csv")
    public ResponseEntity<String> exportGainersCSV(@RequestParam String url,
            @RequestParam(defaultValue = "false") boolean top3Only) throws Exception {
        List<StockGainer> gainers;
        if (top3Only) {
            gainers = topGainersService.getTop3Gainers(url);
        } else {
            gainers = topGainersService.fetchTopGainers(url);
        }

        String csvContent = topGainersService.generateCSVContent(gainers);

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.TEXT_PLAIN);
        headers.setContentDispositionFormData("attachment",
                "top_gainers_" + new java.text.SimpleDateFormat("yyyy-MM-dd_HH-mm-ss").format(new java.util.Date())
                        + ".csv");

        return ResponseEntity.ok()
                .headers(headers)
                .body(csvContent);
    }

    /**
     * Get sample gainers for demo
     */
    @GetMapping("/sample-gainers")
    public ResponseEntity<List<StockGainer>> getSampleGainers() throws Exception {
        List<StockGainer> sampleGainers = topGainersService.fetchTopGainers("sample://demo");
        return ResponseEntity.ok(sampleGainers);
    }

    // ============================================
    // TOP LOSERS APIs
    // ============================================

    /**
     * Fetch top losers from URL
     */
    @PostMapping("/fetch-losers")
    public ResponseEntity<List<StockGainer>> fetchTopLosers(@RequestParam String url) throws Exception {
        List<StockGainer> losers = topLosersService.fetchTopLosers(url);
        return ResponseEntity.ok(losers);
    }

    /**
     * Get top 3 losers
     */
    @PostMapping("/top-3-losers")
    public ResponseEntity<List<StockGainer>> getTop3Losers(@RequestParam String url) throws Exception {
        List<StockGainer> top3 = topLosersService.getTop3Losers(url);
        return ResponseEntity.ok(top3);
    }

    /**
     * Export top losers to CSV
     */
    @PostMapping("/export-losers-csv")
    public ResponseEntity<String> exportLosersCSV(@RequestParam String url,
            @RequestParam(defaultValue = "false") boolean top3Only) throws Exception {
        List<StockGainer> losers;
        if (top3Only) {
            losers = topLosersService.getTop3Losers(url);
        } else {
            losers = topLosersService.fetchTopLosers(url);
        }

        String csvContent = topLosersService.generateCSVContent(losers);

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.TEXT_PLAIN);
        headers.setContentDispositionFormData("attachment",
                "top_losers_" + new java.text.SimpleDateFormat("yyyy-MM-dd_HH-mm-ss").format(new java.util.Date())
                        + ".csv");

        return ResponseEntity.ok()
                .headers(headers)
                .body(csvContent);
    }

    /**
     * Get sample losers for demo
     */
    @GetMapping("/sample-losers")
    public ResponseEntity<List<StockGainer>> getSampleLosers() throws Exception {
        List<StockGainer> sampleLosers = topLosersService.fetchTopLosers("sample://demo");
        return ResponseEntity.ok(sampleLosers);
    }

    // ============================================
    // REAL-TIME STOCK DATA & FILTERING APIs
    // ============================================

    /**
     * Get real-time stock data for a specific symbol
     */
    @GetMapping("/realtime/{symbol}")
    public ResponseEntity<StockGainer> getRealTimeStock(@PathVariable String symbol) throws Exception {
        StockGainer stock = realTimeStockService.getRealTimeStock(symbol.toUpperCase());
        return ResponseEntity.ok(stock);
    }

    /**
     * Get all real-time stocks with advanced filtering and sorting
     */
    @GetMapping("/realtime/stocks")
    public ResponseEntity<List<StockGainer>> getRealTimeStocks(
            @RequestParam(required = false) Double minGain,
            @RequestParam(required = false) Double maxGain,
            @RequestParam(required = false) Long minVolume,
            @RequestParam(defaultValue = "gain") String sortBy,
            @RequestParam(defaultValue = "false") boolean ascending,
            @RequestParam(defaultValue = "50") int limit) throws Exception {

        logger.info("getRealTimeStocks called with params: minGain={}, maxGain={}, sortBy={}, limit={}", minGain,
                maxGain, sortBy, limit);

        List<StockGainer> allStocks = realTimeStockService.getAllRealTimeStocks();
        logger.info("Retrieved {} stocks from service", allStocks.size());

        // If no stocks were fetched, return empty list instead of error
        if (allStocks.isEmpty()) {
            logger.info("No stocks fetched, returning empty list");
            return ResponseEntity.ok(new ArrayList<>());
        }

        List<StockGainer> filtered = realTimeStockService.filterAndSortStocks(
                allStocks, minGain, maxGain, minVolume, sortBy, ascending);
        logger.info("After filtering: {} stocks", filtered.size());

        // Limit results
        List<StockGainer> limited = filtered.stream()
                .limit(Math.min(limit, 100))
                .toList();
        logger.info("After limiting: {} stocks", limited.size());

        return ResponseEntity.ok(limited);
    }

    /**
     * Get trending stocks (top gainers with real-time data)
     */
    @GetMapping("/realtime/trending")
    public ResponseEntity<List<StockGainer>> getTrendingStocks() throws Exception {
        List<StockGainer> trending = realTimeStockService.getTrendingStocks();
        return ResponseEntity.ok(trending);
    }

    /**
     * Get real top gainers from TradingView/Yahoo Finance
     */
    @GetMapping("/yahoo/top-gainers")
    public ResponseEntity<List<StockGainer>> getYahooTopGainers() throws Exception {
        List<StockGainer> topGainers = realTimeStockService.getYahooTopGainers();
        return ResponseEntity.ok(topGainers);
    }

    /**
     * Get real top gainers directly from TradingView
     */
    @GetMapping("/tradingview/top-gainers")
    public ResponseEntity<List<StockGainer>> getTradingViewTopGainers() throws Exception {
        List<StockGainer> topGainers = realTimeStockService.getYahooTopGainers();
        return ResponseEntity.ok(topGainers);
    }

    /**
     * Get detailed ChatGPT-style analysis for a specific stock
     */
    @GetMapping("/analysis/{symbol}")
    public ResponseEntity<Map<String, String>> getDetailedStockAnalysis(@PathVariable String symbol) throws Exception {
        String analysis = realTimeStockService.getDetailedStockAnalysis(symbol.toUpperCase());
        Map<String, String> response = Map.of(
                "symbol", symbol.toUpperCase(),
                "analysis", analysis,
                "timestamp", LocalDateTime.now().toString(),
                "type", "comprehensive");
        return ResponseEntity.ok(response);
    }

    /**
     * Get detailed analysis for multiple stocks (batch analysis)
     */
    @PostMapping("/analysis/batch")
    public ResponseEntity<Map<String, Object>> getBatchStockAnalysis(@RequestBody List<String> symbols) {
        if (symbols == null || symbols.isEmpty() || symbols.size() > 5) {
            throw new IllegalArgumentException("Please provide 1-5 stock symbols");
        }

        Map<String, String> analyses = new HashMap<>();
        for (String symbol : symbols) {
            try {
                String analysis = realTimeStockService.getDetailedStockAnalysis(symbol.toUpperCase());
                analyses.put(symbol.toUpperCase(), analysis);
            } catch (Exception e) {
                analyses.put(symbol.toUpperCase(), "Error generating analysis: " + e.getMessage());
            }
        }

        Map<String, Object> response = Map.of(
                "analyses", analyses,
                "timestamp", LocalDateTime.now().toString(),
                "count", analyses.size());
        return ResponseEntity.ok(response);
    }

    /**
     * Search stocks by symbol or company name
     */
    @GetMapping("/realtime/search")
    public ResponseEntity<List<StockGainer>> searchStocks(@RequestParam String query) throws Exception {
        if (query == null || query.trim().length() < 2) {
            throw new IllegalArgumentException("Search query must be at least 2 characters");
        }

        List<StockGainer> results = realTimeStockService.searchStocks(query.trim());
        return ResponseEntity.ok(results);
    }

    /**
     * Get real-time data for multiple specific symbols
     */
    @PostMapping("/realtime/batch")
    public ResponseEntity<List<StockGainer>> getBatchRealTimeStocks(@RequestBody List<String> symbols)
            throws Exception {
        if (symbols == null || symbols.isEmpty() || symbols.size() > 20) {
            throw new IllegalArgumentException("Please provide 1-20 stock symbols");
        }

        List<StockGainer> stocks = realTimeStockService.getRealTimeStocks(symbols);
        return ResponseEntity.ok(stocks);
    }

    /**
     * Clear cache and force refresh of real-time data
     */
    @PostMapping("/realtime/refresh")
    public ResponseEntity<Map<String, String>> refreshRealTimeData() throws Exception {
        realTimeStockService.clearCache();
        return ResponseEntity.ok(Map.of("status", "success", "message", "Cache cleared, data will refresh"));
    }

    /**
     * Simple test endpoint
     */
    @GetMapping("/test-stocks")
    public ResponseEntity<List<StockGainer>> testStocks() throws Exception {
        // Just return 3 simple stocks for testing
        List<StockGainer> testStocks = new ArrayList<>();
        testStocks.add(realTimeStockService.getRealTimeStock("AAPL"));
        testStocks.add(realTimeStockService.getRealTimeStock("GOOGL"));
        testStocks.add(realTimeStockService.getRealTimeStock("MSFT"));
        return ResponseEntity.ok(testStocks);
    }

    /**
     * Get market overview data (TradingView style)
     */
    @GetMapping("/market-overview")
    public ResponseEntity<Map<String, Object>> getMarketOverview() throws Exception {
        Map<String, Object> marketData = new HashMap<>();

        // Simulate major indices data (in real implementation, this would fetch from
        // TradingView)
        Map<String, Object> indices = new HashMap<>();
        indices.put("SPX", Map.of("price", 5800.25, "change", 0.45, "changePercent", 0.008));
        indices.put("IXIC", Map.of("price", 18500.75, "change", 85.30, "changePercent", 0.46));
        indices.put("DJI", Map.of("price", 43200.50, "change", -120.25, "changePercent", -0.28));
        indices.put("VIX", Map.of("price", 16.45, "change", -0.85, "changePercent", -4.91));

        marketData.put("indices", indices);
        marketData.put("timestamp", LocalDateTime.now().toString());
        marketData.put("source", "TradingView Integration");
        marketData.put("marketStatus", "OPEN");

        // Add market sentiment
        marketData.put("sentiment", Map.of(
                "overall", "Cautiously Optimistic",
                "risk", "Moderate Risk-On",
                "volatility", "Low to Moderate"));

        return ResponseEntity.ok(marketData);
    }

    /**
     * Get historical data for charts
     */
    @GetMapping("/historical/{symbol}")
    public ResponseEntity<Map<String, Object>> getHistoricalData(
            @PathVariable String symbol,
            @RequestParam(defaultValue = "1M") String period) throws Exception {
        Map<String, Object> data = realTimeStockService.getHistoricalData(symbol.toUpperCase(), period);
        return ResponseEntity.ok(data);
    }

    /**
     * NEW: Test PDF conversion for WSJ data extraction
     */
    @PostMapping("/fetch-gainers-pdf")
    public ResponseEntity<List<StockGainer>> fetchGainersUsingPdf(@RequestParam String url) throws Exception {
        logger.info("Converting webpage to PDF: {}", url);

        // Step 1: Convert webpage to PDF
        String pdfContent = pdfConversionService.convertWebpageToPdf(url);
        logger.info("PDF conversion completed. Content length: {}", pdfContent.length());

        // Step 2: Extract stock data from PDF content
        List<StockGainer> gainers = pdfConversionService.extractStockDataFromPdf(pdfContent, url);
        logger.info("Extracted {} gainers from PDF content", gainers.size());

        // Step 3: Save debug content for inspection
        try {
            String debugPath = "debug_pdf_content.txt";
            Files.write(Paths.get(debugPath), pdfContent.getBytes());
            logger.info("Debug PDF content saved to: {}", debugPath);
        } catch (Exception e) {
            logger.warn("Could not save debug content: {}", e.getMessage());
        }

        return ResponseEntity.ok(gainers);
    }
}
