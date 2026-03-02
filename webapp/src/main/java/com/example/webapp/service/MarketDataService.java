package com.example.webapp.service;

import com.example.webapp.config.AppConfig;
import com.example.webapp.model.StockGainer;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;

@Service
public class MarketDataService {
    private static final Logger logger = LoggerFactory.getLogger(MarketDataService.class);
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Cacheable(value = "stockData", key = "#symbol")
    public StockGainer fetchFromYahooFinance(String symbol) {
        try {
            logger.info("Fetching real-time data for {} from Yahoo Finance", symbol);
            String apiUrl = AppConfig.YAHOO_FINANCE_BASE + symbol;
            URL url = new URL(apiUrl);
            HttpURLConnection connection = (HttpURLConnection) url.openConnection();
            connection.setRequestMethod("GET");
            connection.setRequestProperty("User-Agent", "Mozilla/5.0");
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(5000);

            if (connection.getResponseCode() != 200) {
                logger.warn("Yahoo API returned error {} for {}", connection.getResponseCode(), symbol);
                return null;
            }

            StringBuilder response = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream()))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    response.append(line);
                }
            }

            JsonNode rootNode = objectMapper.readTree(response.toString());
            JsonNode chartNode = rootNode.path("chart").path("result").get(0);

            if (chartNode == null)
                return null;

            JsonNode metaNode = chartNode.path("meta");
            double currentPrice = metaNode.path("regularMarketPrice").asDouble();
            double previousClose = metaNode.path("previousClose").asDouble();
            long volume = metaNode.path("regularMarketVolume").asLong();

            double change = currentPrice - previousClose;
            double percentChange = (change / previousClose) * 100;

            StockGainer stock = new StockGainer(symbol, AppConfig.STOCK_SYMBOLS.getOrDefault(symbol, symbol));
            stock.setPrice(currentPrice);
            stock.setPercentChange(percentChange);
            stock.setVolume((int) volume);
            stock.setSource("Yahoo Finance API");

            return stock;
        } catch (Exception e) {
            logger.error("Error fetching from Yahoo for {}: {}", symbol, e.getMessage());
            return null;
        }
    }

    @Cacheable(value = "topGainers")
    public List<StockGainer> fetchTradingViewTopGainers() {
        List<StockGainer> gainers = new ArrayList<>();
        try {
            logger.info("Fetching top gainers from TradingView");
            String requestBody = "{\"filter\":[{\"left\":\"change\",\"operation\":\"greater\",\"right\":0},{\"left\":\"type\",\"operation\":\"equal\",\"right\":\"stock\"},{\"left\":\"exchange\",\"operation\":\"in_range\",\"right\":[\"NASDAQ\",\"NYSE\",\"AMEX\"]}],\"options\":{\"lang\":\"en\"},\"symbols\":{\"query\":{\"types\":[]},\"tickers\":[]},\"columns\":[\"logoid\",\"name\",\"close\",\"change\",\"change_abs\",\"Recommend.All\",\"volume\"],\"sort\":{\"sortBy\":\"change\",\"sortOrder\":\"desc\"},\"range\":[0,50]}";

            URL url = new URL(AppConfig.TRADINGVIEW_SCANNER);
            HttpURLConnection connection = (HttpURLConnection) url.openConnection();
            connection.setRequestMethod("POST");
            connection.setRequestProperty("Content-Type", "application/json");
            connection.setRequestProperty("User-Agent", "Mozilla/5.0");
            connection.setDoOutput(true);
            connection.setConnectTimeout(10000);

            try (var os = connection.getOutputStream()) {
                os.write(requestBody.getBytes());
            }

            if (connection.getResponseCode() == 200) {
                JsonNode rootNode = objectMapper.readTree(connection.getInputStream());
                JsonNode dataNode = rootNode.path("data");
                if (dataNode.isArray()) {
                    for (JsonNode stockNode : dataNode) {
                        JsonNode d = stockNode.path("d");
                        String s = stockNode.path("s").asText();
                        if (s.contains(":"))
                            s = s.split(":")[1];

                        StockGainer stock = new StockGainer(s, d.get(1).asText());
                        stock.setPrice(d.get(2).asDouble());
                        stock.setPercentChange(d.get(3).asDouble());
                        stock.setVolume(d.get(6).asInt());
                        stock.setSource("TradingView");
                        gainers.add(stock);
                    }
                }
            }
        } catch (Exception e) {
            logger.error("Error fetching TradingView gainers: {}", e.getMessage());
        }
        return gainers;
    }
}
