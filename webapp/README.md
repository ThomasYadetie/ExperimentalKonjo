# 🚀 Spring Boot Web Application

A modern, responsive web application built with Spring Boot, featuring a beautiful UI and interactive functionality.

## ✨ Features

- **Modern Spring Boot 3.2.0** - Latest version with enhanced performance
- **Responsive Design** - Works perfectly on desktop, tablet, and mobile
- **Bootstrap 5** - Modern CSS framework for beautiful UI components
- **Thymeleaf Templates** - Server-side templating engine
- **Interactive Forms** - Form handling with validation
- **Gradient Backgrounds** - Beautiful visual effects
- **Modal Dialogs** - Interactive user experience
- **Navigation Menu** - Clean and intuitive navigation

## 🛠️ Technology Stack

- **Backend**: Spring Boot 3.2.0
- **Frontend**: Bootstrap 5.3.2, jQuery 3.7.1
- **Templates**: Thymeleaf
- **Build Tool**: Maven
- **Java Version**: 17

## 📁 Project Structure

```
webapp/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/webapp/
│   │   │       ├── WebApplication.java          # Main application class
│   │   │       └── controller/
│   │   │           └── HomeController.java      # Web controller
│   │   └── resources/
│   │       ├── application.properties           # Configuration
│   │       └── templates/
│   │           ├── home.html                    # Home page
│   │           ├── about.html                   # About page
│   │           └── greeting.html                # Greeting page
│   └── test/                                    # Test files
├── pom.xml                                      # Maven configuration
└── README.md                                    # This file
```

## 🚀 Getting Started

### Prerequisites

- Java 17 or higher
- Maven 3.6 or higher
- Your favorite IDE (IntelliJ IDEA, Eclipse, VS Code)

### Installation

1. **Clone or download the project**
   ```bash
   cd webapp
   ```

2. **Build the project**
   ```bash
   mvn clean install
   ```

3. **Run the application**
   ```bash
   mvn spring-boot:run
   ```

4. **Access the application**
   Open your browser and navigate to: `http://localhost:8080`

## 📱 Pages

### Home Page (`/`)
- Welcome message with hero section
- Feature cards showcasing application capabilities
- Interactive "Get Started" button with modal form
- Responsive design with gradient backgrounds

### About Page (`/about`)
- Technology stack information
- Feature list
- Getting started guide
- Professional layout with cards

### Greeting Page (`/greet`)
- Personalized greeting after form submission
- Navigation back to other pages
- Celebration animation and styling

## 🎨 UI Features

- **Gradient Backgrounds** - Beautiful color transitions
- **Hover Effects** - Interactive card animations
- **Modal Dialogs** - Bootstrap modals for forms
- **Responsive Navigation** - Mobile-friendly menu
- **Custom Buttons** - Styled with gradients and animations
- **Card Layouts** - Clean information presentation

## 🔧 Configuration

The application is configured via `application.properties`:

- **Server Port**: 8080
- **Thymeleaf**: Templates with caching disabled for development
- **Static Resources**: WebJars for Bootstrap and jQuery
- **Development Tools**: Hot reload enabled

## 🧪 Testing

Run tests with:
```bash
mvn test
```

## 📦 Building for Production

Create a JAR file:
```bash
mvn clean package
```

Run the JAR:
```bash
java -jar target/webapp-1.0.0.jar
```

## 🔍 API Endpointsld

- `GET /` - Home page
- `GET /about` - About page
- `POST /greet` - Form submission endpoint

## 🎯 Key Features Demonstrated

1. **MVC Pattern** - Clean separation of concerns
2. **Form Handling** - POST requests with parameter binding
3. **Template Engine** - Dynamic content with Thymeleaf
4. **Static Resources** - CSS, JS, and WebJars integration
5. **Responsive Design** - Mobile-first approach
6. **Modern UI** - Bootstrap 5 components and custom styling

## 🚀 Deployment

This application can be deployed to:
- **Local Development** - Run with `mvn spring-boot:run`
- **Cloud Platforms** - Deploy to Heroku, AWS, Google Cloud
- **Docker** - Containerize with Dockerfile
- **Traditional Servers** - Deploy WAR file to Tomcat

## 📝 License

This project is open source and available under the MIT License.

## 🤝 Contributing

Feel free to contribute to this project by:
- Reporting bugs
- Suggesting new features
- Submitting pull requests

---

**Happy Coding! 🎉**
