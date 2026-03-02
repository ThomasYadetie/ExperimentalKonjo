# Sketch to 3D Converter 🏠

A client-side web application that converts 2D floor plan sketches (Images or PDFs) into 3D models using OpenCV.js and Three.js.

## Features
- **PDF & Image Support**: Upload `.pdf`, `.png`, or `.jpg` floor plans.
- **Auto-Extraction**: Uses computer vision to detect walls in high-contrast sketches.
- **3D Visualization**: Instantly extrudes the 2D plan into a 3D model you can rotate and zoom.
- **Client-Side**: Processing happens entirely in your browser; no data is sent to a server.

## How to Run
Since this project uses ES modules and loads workers (for PDF.js), you cannot simply double-click `index.html`. You need a local server.

### Option 1: Using `surge` (Easiest)
Deploy it largely to the web for free:
```bash
npx surge
```

### Option 2: Using Python SimpleHTTPServer
Run this command in the `3d` folder:
```bash
python3 -m http.server
```
Then open [http://localhost:8000](http://localhost:8000).

### Option 3: Using VS Code Live Server
If you have the "Live Server" extension installed, right-click `index.html` and choose "Open with Live Server".
