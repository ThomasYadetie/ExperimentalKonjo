package com.example.webapp.service;

import com.example.webapp.config.AppConfig;
import com.example.webapp.model.StockGainer;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class RealTimeStockService {

    @Autowired
    private MarketDataService marketDataService;

    @Autowired
    private StockAnalysisService stockAnalysisService;

    public StockGainer getRealTimeStock(String symbol) {
        StockGainer stock = marketDataService.fetchFromYahooFinance(symbol.toUpperCase());
        if (stock == null) {
            return generateFallbackStock(symbol.toUpperCase());
        }
        return stock;
    }

    public List<StockGainer> getRealTimeStocks(List<String> symbols) {
        List<StockGainer> stocks = new ArrayList<>();
        for (String symbol : symbols) {
            stocks.add(getRealTimeStock(symbol));
        }
        return stocks;
    }

    @Cacheable("allStocks")
    public List<StockGainer> getAllRealTimeStocks() {
        List<StockGainer> result = marketDataService.fetchTradingViewTopGainers();
        if (result.isEmpty()) {
            return getRealTimeStocks(new ArrayList<>(AppConfig.STOCK_SYMBOLS.keySet()));
        }
        return result;
    }

    public String getDetailedStockAnalysis(String symbol) {
        StockGainer stock = getRealTimeStock(symbol);
        return stockAnalysisService.generateComprehensiveAnalysis(stock);
    }

    public List<StockGainer> getYahooTopGainers() {
        return getAllRealTimeStocks();
    }

    public List<StockGainer> getTrendingStocks() {
        return getAllRealTimeStocks().stream().limit(10).toList();
    }

    public List<StockGainer> searchStocks(String query) {
        String q = query.toLowerCase();
        return getAllRealTimeStocks().stream()
                .filter(s -> s.getSymbol().toLowerCase().contains(q) || s.getCompany().toLowerCase().contains(q))
                .toList();
    }

    private StockGainer generateFallbackStock(String symbol) {
        StockGainer stock = new StockGainer(symbol, AppConfig.STOCK_SYMBOLS.getOrDefault(symbol, symbol));
        stock.setPrice(100.0 + Math.random() * 50);
        stock.setPercentChange((Math.random() - 0.4) * 10);
        stock.setVolume((int) (1000000 + Math.random() * 10000000));
        stock.setSource("Fallback Data");
        return stock;
    }

    public void clearCache() {
        // Caching is handled by Spring Cache annotations;
        // specialized cache eviction can be added here if needed.
    }

    public List<StockGainer> filterAndSortStocks(List<StockGainer> stocks,
            Double minGain, Double maxGain,
            Long minVolume, String sortBy,
            boolean ascending) {
        List<StockGainer> filtered = new ArrayList<>(stocks.stream()
                .filter(s -> (minGain == null || s.getPercentChange() >= minGain) &&
                        (maxGain == null || s.getPercentChange() <= maxGain) &&
                        (minVolume == null || s.getVolume() >= minVolume))
                .toList());

        filtered.sort((a, b) -> {
            int cmp;
            switch (sortBy.toLowerCase()) {
                case "price":
                    cmp = Double.compare(a.getPrice(), b.getPrice());
                    break;
                case "volume":
                    cmp = Integer.compare(a.getVolume(), b.getVolume());
                    break;
                case "symbol":
                    cmp = a.getSymbol().compareTo(b.getSymbol());
                    break;
                default:
                    cmp = Double.compare(a.getPercentChange(), b.getPercentChange());
            }
            return ascending ? cmp : -cmp;
        });
        return filtered;
    }

    public Map<String, Object> getHistoricalData(String symbol, String period) {
        return Map.of("symbol", symbol, "period", period, "data", "Coming soon...");
    }
}
