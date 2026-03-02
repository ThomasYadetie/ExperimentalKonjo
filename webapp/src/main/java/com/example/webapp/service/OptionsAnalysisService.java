package com.example.webapp.service;

import com.example.webapp.model.OptionsAnalysisResult;
import com.example.webapp.model.StockRecommendation;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.core.type.TypeReference;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.http.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;

import java.time.LocalDateTime;

import java.util.*;

/**
 * Service for options analysis using Google Gemini Pro AI
 */
@Service
public class OptionsAnalysisService {

    @Value("${gemini.api.key:}")
    private String geminiApiKey;

    private final RestTemplate restTemplate = new RestTemplate();
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Generate options analysis using Google Gemini Pro
     */
    public OptionsAnalysisResult analyzeOptionsTrade(double budget, int timeHorizonMonths) {
        try {
            String prompt = buildOptionsAnalysisPrompt(budget, timeHorizonMonths);
            String analysis = callGeminiPro(prompt);

            return parseAnalysisResult(analysis, budget, timeHorizonMonths);

        } catch (Exception e) {
            return createFallbackAnalysis(budget, timeHorizonMonths, e.getMessage());
        }
    }

    /**
     * Build the prompt for Gemini Pro analysis
     */
    private String buildOptionsAnalysisPrompt(double budget, int timeHorizonMonths) {
        return "I have 1000$ and want buy a options trade either call option or put, first find me the best trade I can make right now today based on information you can find online to give me the biggest return with in the next 2-4 month. Please provide your response in JSON format with these fields: recommendation (CALL or PUT), symbol, companyName, reasoning, strikePrice, expirationDate, currentStockPrice, optionPrice, contractsAffordable, totalInvestment, potentialReturn, potentialReturnPercent, riskFactors (array), catalysts (array), confidence, marketAnalysis, disclaimer.";
    }

    /**
     * Call Google Gemini 2.0 Flash API
     */
    private String callGeminiPro(String prompt) throws Exception {
        String apiKey = geminiApiKey;
        if (apiKey == null || apiKey.isEmpty()) {
            apiKey = System.getenv("GEMINI_API_KEY");
        }
        if (apiKey == null || apiKey.isEmpty()) {
            throw new Exception("Gemini API key not configured");
        }

        String url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";

        Map<String, Object> requestBody = new HashMap<>();
        Map<String, Object> content = new HashMap<>();
        Map<String, Object> part = new HashMap<>();

        part.put("text", prompt);
        content.put("parts", Arrays.asList(part));
        requestBody.put("contents", Arrays.asList(content));

        // Add generation config for better responses
        Map<String, Object> generationConfig = new HashMap<>();
        generationConfig.put("temperature", 0.7);
        generationConfig.put("topK", 40);
        generationConfig.put("topP", 0.95);
        generationConfig.put("maxOutputTokens", 2048);
        requestBody.put("generationConfig", generationConfig);

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("X-goog-api-key", apiKey);

        HttpEntity<Map<String, Object>> entity = new HttpEntity<>(requestBody, headers);

        ParameterizedTypeReference<Map<String, Object>> typeRef = new ParameterizedTypeReference<Map<String, Object>>() {
        };
        ResponseEntity<Map<String, Object>> response = restTemplate.exchange(url, HttpMethod.POST, entity, typeRef);

        if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
            Map<String, Object> responseBody = response.getBody();
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> candidates = (List<Map<String, Object>>) responseBody.get("candidates");

            if (candidates != null && !candidates.isEmpty()) {
                Map<String, Object> candidate = candidates.get(0);
                @SuppressWarnings("unchecked")
                Map<String, Object> content2 = (Map<String, Object>) candidate.get("content");
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> parts = (List<Map<String, Object>>) content2.get("parts");

                if (parts != null && !parts.isEmpty()) {
                    return (String) parts.get(0).get("text");
                }
            }
        }

        throw new Exception("Failed to get response from Gemini Pro");
    }

    /**
     * Parse the analysis result from Gemini Pro response
     */
    private OptionsAnalysisResult parseAnalysisResult(String analysis, double budget, int timeHorizonMonths) {
        try {
            // Try to extract JSON from the response
            String jsonPart = extractJsonFromResponse(analysis);
            TypeReference<Map<String, Object>> typeRef = new TypeReference<Map<String, Object>>() {
            };
            Map<String, Object> analysisData = objectMapper.readValue(jsonPart, typeRef);

            OptionsAnalysisResult result = new OptionsAnalysisResult();
            result.setRecommendation((String) analysisData.get("recommendation"));
            result.setSymbol((String) analysisData.get("symbol"));
            result.setCompanyName((String) analysisData.get("companyName"));
            result.setReasoning((String) analysisData.get("reasoning"));
            result.setStrikePrice(parseDouble(analysisData.get("strikePrice")));
            result.setExpirationDate((String) analysisData.get("expirationDate"));
            result.setCurrentStockPrice(parseDouble(analysisData.get("currentStockPrice")));
            result.setOptionPrice(parseDouble(analysisData.get("optionPrice")));
            result.setContractsAffordable(parseInt(analysisData.get("contractsAffordable")));
            result.setTotalInvestment(parseDouble(analysisData.get("totalInvestment")));
            result.setPotentialReturn(parseDouble(analysisData.get("potentialReturn")));
            result.setPotentialReturnPercent(parseDouble(analysisData.get("potentialReturnPercent")));
            result.setConfidence((String) analysisData.get("confidence"));
            result.setMarketAnalysis((String) analysisData.get("marketAnalysis"));
            result.setDisclaimer((String) analysisData.get("disclaimer"));

            // Handle arrays
            if (analysisData.get("riskFactors") instanceof List) {
                @SuppressWarnings("unchecked")
                List<String> riskFactors = (List<String>) analysisData.get("riskFactors");
                result.setRiskFactors(riskFactors);
            }
            if (analysisData.get("catalysts") instanceof List) {
                @SuppressWarnings("unchecked")
                List<String> catalysts = (List<String>) analysisData.get("catalysts");
                result.setCatalysts(catalysts);
            }

            result.setAnalysisDate(LocalDateTime.now());
            result.setBudget(budget);
            result.setTimeHorizonMonths(timeHorizonMonths);
            result.setSource("Google Gemini Pro AI");

            return result;

        } catch (Exception e) {
            return createFallbackAnalysis(budget, timeHorizonMonths, "Failed to parse AI response: " + e.getMessage());
        }
    }

    /**
     * Extract JSON from the AI response
     */
    private String extractJsonFromResponse(String response) {
        // Look for JSON block in the response
        int startIndex = response.indexOf("{");
        int endIndex = response.lastIndexOf("}");

        if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
            return response.substring(startIndex, endIndex + 1);
        }

        // If no JSON found, return the full response
        return response;
    }

    /**
     * Safely parse double values from AI response
     */
    private double parseDouble(Object value) {
        if (value == null)
            return 0.0;
        if (value instanceof Number)
            return ((Number) value).doubleValue();
        if (value instanceof String) {
            try {
                return Double.parseDouble((String) value);
            } catch (NumberFormatException e) {
                return 0.0;
            }
        }
        return 0.0;
    }

    /**
     * Safely parse int values from AI response
     */
    private int parseInt(Object value) {
        if (value == null)
            return 0;
        if (value instanceof Number)
            return ((Number) value).intValue();
        if (value instanceof String) {
            try {
                return Integer.parseInt((String) value);
            } catch (NumberFormatException e) {
                return 0;
            }
        }
        return 0;
    }

    /**
     * Create fallback analysis when AI is not available
     */
    private OptionsAnalysisResult createFallbackAnalysis(double budget, int timeHorizonMonths, String errorMessage) {
        OptionsAnalysisResult result = new OptionsAnalysisResult();
        result.setRecommendation("CALL");
        result.setSymbol("SPY");
        result.setCompanyName("SPDR S&P 500 ETF Trust");
        result.setReasoning(
                "Fallback analysis - AI service unavailable. SPY calls are a common high-volume options play with good liquidity.");
        result.setStrikePrice(450.0);
        result.setExpirationDate("2025-12-20");
        result.setCurrentStockPrice(445.0);
        result.setOptionPrice(8.50);
        result.setContractsAffordable((int) (budget / (result.getOptionPrice() * 100)));
        result.setTotalInvestment(result.getContractsAffordable() * result.getOptionPrice() * 100);
        result.setPotentialReturn(result.getTotalInvestment() * 2.0); // 200% return assumption
        result.setPotentialReturnPercent(200.0);
        result.setConfidence("MEDIUM");
        result.setMarketAnalysis("Market conditions analysis unavailable due to AI service error.");
        result.setDisclaimer("This is a fallback analysis. AI service error: " + errorMessage);
        result.setRiskFactors(Arrays.asList("Market volatility", "Time decay", "AI service unavailable"));
        result.setCatalysts(Arrays.asList("Market momentum", "Economic conditions"));
        result.setAnalysisDate(LocalDateTime.now());
        result.setBudget(budget);
        result.setTimeHorizonMonths(timeHorizonMonths);
        result.setSource("Fallback Analysis");

        return result;
    }

    /**
     * Analyze and return 3-5 stock recommendations with Robinhood links
     */
    public List<StockRecommendation> analyzeStockRecommendations(double budget, int timeHorizonMonths) {
        try {
            String prompt = buildStockRecommendationsPrompt(budget, timeHorizonMonths);
            String analysis = callGeminiPro(prompt);

            return parseStockRecommendations(analysis);

        } catch (Exception e) {
            return createFallbackStockRecommendations(e.getMessage());
        }
    }

    /**
     * Build the prompt for stock recommendations
     */
    private String buildStockRecommendationsPrompt(double budget, int timeHorizonMonths) {
        return "I have $" + budget
                + " and want to find 3-5 stock recommendations for potential options trading within the next "
                + timeHorizonMonths + " months. " +
                "Please provide your response as a JSON array with 3-5 stock recommendations. " +
                "Each recommendation should have: symbol (stock ticker), companyName (full company name). " +
                "Focus on stocks with high potential for options trading. " +
                "Return ONLY a valid JSON array in this format: " +
                "[{\"symbol\": \"AAPL\", \"companyName\": \"Apple Inc.\"}, {\"symbol\": \"TSLA\", \"companyName\": \"Tesla Inc.\"}, ...]";
    }

    /**
     * Parse stock recommendations from AI response
     */
    private List<StockRecommendation> parseStockRecommendations(String analysis) {
        try {
            // Try to extract JSON array from the response
            String jsonPart = extractJsonArrayFromResponse(analysis);
            List<Map<String, Object>> recommendationsData = objectMapper.readValue(
                    jsonPart,
                    new TypeReference<List<Map<String, Object>>>() {
                    });

            List<StockRecommendation> recommendations = new ArrayList<>();
            for (Map<String, Object> data : recommendationsData) {
                StockRecommendation rec = new StockRecommendation();
                rec.setSymbol((String) data.get("symbol"));
                rec.setCompanyName((String) data.get("companyName"));
                // robinhoodLink is auto-generated in setSymbol
                recommendations.add(rec);
            }

            // Ensure we have 3-5 recommendations
            if (recommendations.size() < 3) {
                return createFallbackStockRecommendations("AI returned fewer than 3 recommendations");
            }

            // Limit to 5 if more than 5
            if (recommendations.size() > 5) {
                return recommendations.subList(0, 5);
            }

            return recommendations;

        } catch (Exception e) {
            return createFallbackStockRecommendations("Failed to parse AI response: " + e.getMessage());
        }
    }

    /**
     * Extract JSON array from the AI response
     */
    private String extractJsonArrayFromResponse(String response) {
        // Look for JSON array in the response
        int startIndex = response.indexOf("[");
        int endIndex = response.lastIndexOf("]");

        if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
            return response.substring(startIndex, endIndex + 1);
        }

        // If no array found, try to find JSON object array
        startIndex = response.indexOf("{");
        endIndex = response.lastIndexOf("}");

        if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
            // Wrap single object in array
            return "[" + response.substring(startIndex, endIndex + 1) + "]";
        }

        // If no JSON found, return empty array
        return "[]";
    }

    /**
     * Create fallback stock recommendations when AI is not available
     */
    private List<StockRecommendation> createFallbackStockRecommendations(String errorMessage) {
        List<StockRecommendation> recommendations = new ArrayList<>();

        recommendations.add(new StockRecommendation("AAPL", "Apple Inc."));
        recommendations.add(new StockRecommendation("TSLA", "Tesla Inc."));
        recommendations.add(new StockRecommendation("NVDA", "NVIDIA Corporation"));
        recommendations.add(new StockRecommendation("MSFT", "Microsoft Corporation"));
        recommendations.add(new StockRecommendation("GOOGL", "Alphabet Inc."));

        return recommendations;
    }

    /**
     * Get market data for a specific symbol (placeholder for real market data
     * integration)
     */
    public Map<String, Object> getMarketData(String symbol) {
        Map<String, Object> marketData = new HashMap<>();
        marketData.put("symbol", symbol);
        marketData.put("currentPrice", 100.0 + Math.random() * 200.0);
        marketData.put("volume", 1000000 + (int) (Math.random() * 5000000));
        marketData.put("volatility", 0.2 + Math.random() * 0.3);
        marketData.put("lastUpdated", LocalDateTime.now().toString());

        return marketData;
    }
}
