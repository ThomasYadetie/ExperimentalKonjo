package com.example.webapp.controller;

import com.example.webapp.model.WebsiteContent;
import com.example.webapp.service.WebsiteScannerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * Controller for handling home page and website scanning requests
 */
@Controller
public class HomeController {

    @Autowired
    private WebsiteScannerService websiteScannerService;

    /**
     * Handles GET request to the home page
     * @param model Spring MVC model for passing data to view
     * @return the name of the view template to render
     */
    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("title", "Welcome to Website Scanner");
        model.addAttribute("message", "Scan and analyze any website content!");
        return "home";
    }

    /**
     * Handles GET request to the about page
     * @param model Spring MVC model for passing data to view
     * @return the name of the view template to render
     */
    @GetMapping("/about")
    public String about(Model model) {
        model.addAttribute("title", "About Website Scanner");
        model.addAttribute("message", "Learn more about our website scanning capabilities.");
        return "about";
    }

    /**
     * Handles POST request for form submission
     * @param name the name parameter from the form
     * @param model Spring MVC model for passing data to view
     * @return the name of the view template to render
     */
    @PostMapping("/greet")
    public String greet(@RequestParam String name, Model model) {
        model.addAttribute("title", "Greeting");
        model.addAttribute("message", "Hello, " + name + "! Welcome to our website scanner!");
        return "greeting";
    }

    /**
     * Handles GET request to the scanner page
     * @param model Spring MVC model for passing data to view
     * @return the name of the view template to render
     */
    @GetMapping("/scanner")
    public String scanner(Model model) {
        model.addAttribute("title", "Website Scanner");
        model.addAttribute("message", "Enter a URL to scan and analyze its content");
        return "scanner";
    }

    /**
     * Handles POST request for website scanning
     * @param url the URL to scan
     * @param model Spring MVC model for passing data to view
     * @return the name of the view template to render
     */
    @PostMapping("/scan")
    public String scanWebsite(@RequestParam String url, Model model) {
        model.addAttribute("title", "Scan Results");
        
        if (url == null || url.trim().isEmpty()) {
            model.addAttribute("error", "Please enter a valid URL");
            return "scanner";
        }
        
        if (!websiteScannerService.isValidUrl(url)) {
            model.addAttribute("error", "Please enter a valid URL (e.g., https://example.com)");
            return "scanner";
        }
        
        try {
            WebsiteContent content = websiteScannerService.scanWebsite(url);
            model.addAttribute("content", content);
            model.addAttribute("scannedUrl", url);
            
            if ("SUCCESS".equals(content.getScanStatus())) {
                model.addAttribute("success", "Website scanned successfully!");
            } else {
                model.addAttribute("error", "Failed to scan website: " + content.getErrorMessage());
            }
            
        } catch (Exception e) {
            model.addAttribute("error", "An error occurred while scanning: " + e.getMessage());
        }
        
        return "scanner";
    }
}
