package com.example.webapp.controller;

import com.example.webapp.model.StockGainer;
import com.example.webapp.service.TopTickersService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;

import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/top-tickers")
public class TopTickersController {

    @Autowired
    private TopTickersService topTickersService;

    /**
     * Displays the Top Tickers page.
     *
     * @param model The Spring UI model.
     * @return The name of the Thymeleaf template to render.
     */
    @GetMapping
    public String getTopTickersPage(Model model) {
        model.addAttribute("title", "Top Tickers");
        model.addAttribute("message", "Real-time top trending tickers from ceowatcher.com");
        return "top-tickers"; // This will resolve to src/main/resources/templates/top-tickers.html
    }

    /**
     * API endpoint to fetch top tickers.
     *
     * @return A list of StockGainer objects representing the top tickers.
     */
    @GetMapping("/api")
    @ResponseBody
    public ResponseEntity<?> getTopTickersApi() {
        try {
            List<StockGainer> topTickers = topTickersService.fetchTopTickers();
            return ResponseEntity.ok(topTickers);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", "Failed to fetch top tickers: " + e.getMessage()));
        }
    }
}
