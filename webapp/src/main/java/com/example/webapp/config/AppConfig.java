package com.example.webapp.config;

import org.springframework.context.annotation.Configuration;
import java.util.HashMap;
import java.util.Map;

@Configuration
public class AppConfig {

    public static final Map<String, String> STOCK_SYMBOLS = new HashMap<>();

    static {
        STOCK_SYMBOLS.put("AAPL", "Apple Inc.");
        STOCK_SYMBOLS.put("GOOGL", "Alphabet Inc.");
        STOCK_SYMBOLS.put("MSFT", "Microsoft Corporation");
        STOCK_SYMBOLS.put("AMZN", "Amazon.com Inc.");
        STOCK_SYMBOLS.put("TSLA", "Tesla Inc.");
        STOCK_SYMBOLS.put("META", "Meta Platforms Inc.");
        STOCK_SYMBOLS.put("NVDA", "NVIDIA Corporation");
        STOCK_SYMBOLS.put("NFLX", "Netflix Inc.");
        STOCK_SYMBOLS.put("AMD", "Advanced Micro Devices");
        STOCK_SYMBOLS.put("INTC", "Intel Corporation");
        STOCK_SYMBOLS.put("JPM", "JPMorgan Chase & Co.");
        STOCK_SYMBOLS.put("BAC", "Bank of America Corp.");
        STOCK_SYMBOLS.put("WMT", "Walmart Inc.");
        STOCK_SYMBOLS.put("JNJ", "Johnson & Johnson");
        STOCK_SYMBOLS.put("PG", "Procter & Gamble Co.");
        STOCK_SYMBOLS.put("DIS", "The Walt Disney Company");
        STOCK_SYMBOLS.put("V", "Visa Inc.");
        STOCK_SYMBOLS.put("MA", "Mastercard Inc.");
        STOCK_SYMBOLS.put("UNH", "UnitedHealth Group");
        STOCK_SYMBOLS.put("HD", "The Home Depot");
        STOCK_SYMBOLS.put("TD", "Toronto-Dominion Bank");
        STOCK_SYMBOLS.put("SHOP", "Shopify Inc.");
        STOCK_SYMBOLS.put("CNQ", "Canadian Natural Resources");
        STOCK_SYMBOLS.put("RY", "Royal Bank of Canada");
        STOCK_SYMBOLS.put("BMO", "Bank of Montreal");
        STOCK_SYMBOLS.put("BNS", "Bank of Nova Scotia");
        STOCK_SYMBOLS.put("ENB", "Enbridge Inc.");
        STOCK_SYMBOLS.put("CP", "Canadian Pacific Railway");
        STOCK_SYMBOLS.put("CNR", "Canadian National Railway");
        STOCK_SYMBOLS.put("SU", "Suncor Energy Inc.");
        STOCK_SYMBOLS.put("COST", "Costco Wholesale Corp");
        STOCK_SYMBOLS.put("CRM", "Salesforce Inc.");
        STOCK_SYMBOLS.put("ORCL", "Oracle Corporation");
        STOCK_SYMBOLS.put("ADBE", "Adobe Inc.");
        STOCK_SYMBOLS.put("PYPL", "PayPal Holdings Inc.");
        STOCK_SYMBOLS.put("ARM", "Arm Holdings plc");
        STOCK_SYMBOLS.put("FSLR", "First Solar Inc.");
        STOCK_SYMBOLS.put("PLCE", "Children's Place Inc.");
        STOCK_SYMBOLS.put("CNEY", "CN Energy Group Inc.");
    }

    // API Endpoints
    public static final String YAHOO_FINANCE_BASE = "https://query1.finance.yahoo.com/v8/finance/chart/";
    public static final String TRADINGVIEW_SCANNER = "https://scanner.tradingview.com/america/scan";
}
