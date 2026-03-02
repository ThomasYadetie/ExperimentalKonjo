// Global Variables
let cvReady = false;
let scene, camera, renderer, controls;
let wallHeight = 250; // cm
let pixelsPerMeter = 20; // Default scale: 20px = 1m

// DOM Elements
const fileInput = document.getElementById('file-input');
const statusMsg = document.getElementById('status-msg');
const canvas2d = document.getElementById('canvas-2d');
const ctx2d = canvas2d.getContext('2d');
const wallHeightInput = document.getElementById('wall-height');
const toggleDebug = document.getElementById('toggle-debug');
const debugContainer = document.getElementById('debug-container');

// Event Listeners
fileInput.addEventListener('change', handleFileUpload);
wallHeightInput.addEventListener('input', (e) => {
    wallHeight = parseInt(e.target.value);
    document.getElementById('wall-height-val').innerText = wallHeight + " cm";
    // TODO: Re-extrude if model exists
});
toggleDebug.addEventListener('change', (e) => {
    debugContainer.style.display = e.target.checked ? 'block' : 'none';
});

// OpenCV Initialization
function onOpenCvReady() {
    cvReady = true;
    statusMsg.innerText = "Ready to upload.";
    console.log("OpenCV.js is ready.");
}

// ---------------------------------------------------------
// INPUT HANDLING (Image & PDF)
// ---------------------------------------------------------

async function handleFileUpload(e) {
    const file = e.target.files[0];
    if (!file) return;

    statusMsg.innerText = "Processing...";

    if (file.type === 'application/pdf') {
        try {
            await processPdf(file);
        } catch (err) {
            console.error("PDF Error:", err);
            statusMsg.innerText = "Error reading PDF.";
        }
    } else {
        processImageFile(file);
    }
}

function processImageFile(file) {
    const reader = new FileReader();
    reader.onload = (e) => {
        const img = new Image();
        img.onload = () => {
            renderToCanvas(img);
        };
        img.src = e.target.result;
    };
    reader.readAsDataURL(file);
}

async function processPdf(file) {
    const arrayBuffer = await file.arrayBuffer();
    const pdf = await pdfjsLib.getDocument(arrayBuffer).promise;

    // Fetch the first page
    const page = await pdf.getPage(1);

    const viewport = page.getViewport({ scale: 1.5 }); // 1.5x scale for better quality

    // Create a temporary canvas for PDF rendering
    const tempCanvas = document.createElement('canvas');
    const tempCtx = tempCanvas.getContext('2d');
    tempCanvas.height = viewport.height;
    tempCanvas.width = viewport.width;

    const renderContext = {
        canvasContext: tempCtx,
        viewport: viewport
    };

    await page.render(renderContext).promise;

    // Convert PDF canvas to standard image for our pipeline
    const img = new Image();
    img.onload = () => {
        renderToCanvas(img);
    };
    img.src = tempCanvas.toDataURL('image/png');
}

function renderToCanvas(img) {
    // Resize logic to fit sidebar if needed, but for processing we want good resolution
    // For the preview canvas, we'll just draw it.

    // Set canvas dimensions to match image
    canvas2d.width = img.width;
    canvas2d.height = img.height;

    ctx2d.drawImage(img, 0, 0);

    statusMsg.innerText = "Image loaded.";

    // Trigger processing
    if (cvReady) {
        processFloorPlan();
    } else {
        statusMsg.innerText = "OpenCV not ready yet.";
    }
}

// ---------------------------------------------------------
// IMAGE PROCESSING (OpenCV)
// ---------------------------------------------------------

async function processFloorPlan() {
    statusMsg.innerText = "Detecting walls...";

    // 1. Read image from canvas
    let src = cv.imread(canvas2d);
    let dst = new cv.Mat();
    let gray = new cv.Mat();
    let hierarchy = new cv.Mat();
    let contours = new cv.MatVector();

    // 2. Convert to Grayscale
    cv.cvtColor(src, gray, cv.COLOR_RGBA2GRAY, 0);

    // 3. Threshold (Binary)
    // Invert so walls (usually black) become white (255) and background becomes black (0)
    // If the sketch is already white-on-black, we might need to adjust. 
    // Assuming standard black ink on white paper:
    cv.threshold(gray, dst, 200, 255, cv.THRESH_BINARY_INV);

    // 4. Find Contours
    cv.findContours(dst, contours, hierarchy, cv.RETR_EXTERNAL, cv.CHAIN_APPROX_SIMPLE);

    // 5. Filter & Process Contours
    let walls = [];
    for (let i = 0; i < contours.size(); ++i) {
        let cnt = contours.get(i);
        let area = cv.contourArea(cnt);

        // Filter small noise
        if (area > 500) {
            // Simplify contour
            let approx = new cv.Mat();
            let perimeter = cv.arcLength(cnt, true);
            cv.approxPolyDP(cnt, approx, 0.02 * perimeter, true);

            // Store points
            let points = [];
            for (let j = 0; j < approx.rows; ++j) {
                points.push({
                    x: approx.data32S[j * 2],
                    y: approx.data32S[j * 2 + 1]
                });
            }
            walls.push(points);
            approx.delete();
        }
    }

    // cleanup
    src.delete(); dst.delete(); gray.delete(); hierarchy.delete(); contours.delete();

    statusMsg.innerText = `Found ${walls.length} large structures. Scanning text...`;

    // Perform OCR
    await performOCR();

    generate3DModel(walls);
}

async function performOCR() {
    statusMsg.innerText = "Reading measurements (OCR)...";
    const scaleInfo = document.getElementById('scale-info');

    try {
        const { data: { text, words } } = await Tesseract.recognize(
            canvas2d,
            'eng',
            { logger: m => console.log(m) }
        );

        console.log("OCR Result:", text);

        // Simple Heuristic: Find largest number => Largest Dimension
        // 1. Extract all numbers
        const numbers = words.map(w => {
            const num = parseFloat(w.text.replace(/[^0-9.]/g, ''));
            return isNaN(num) ? 0 : num;
        }).filter(n => n > 0 && n < 1000); // Filter insane values

        if (numbers.length > 0) {
            const maxVal = Math.max(...numbers);
            // Assume the width of the canvas corresponds roughly to 1.5x the max dimension found 
            // (very rough heuristic for demo purposes)

            // Better heuristic: Just guess usually drawings are 10m - 20m wide
            // If we found "15.0", and canvas width is 800, maybe scale is 800/20 = 40px/m?

            // Let's just create a synthetic scale for now based on finding *any* measurement
            scaleInfo.innerHTML = `Found measurements!<br>
                                   Max detected: <strong>${maxVal}</strong><br>
                                   <small>Using dynamic scale.</small>`;

            // Adjust pixelsPerMeter based on this. 
            // If maxVal is > 100, it might be in cm or mm. If < 20, likely meters.
            if (maxVal > 100) {
                // Likely cm. Say max dimension is 1000cm (10m).
                // pixelsPerMeter = canvasWidth / 10
                pixelsPerMeter = canvas2d.width / (maxVal / 100);
            } else {
                // Likely meters
                pixelsPerMeter = canvas2d.width / (maxVal * 1.2);
            }

        } else {
            scaleInfo.innerHTML = "No distinct measurements found.<br><small>Using default scale.</small>";
        }

    } catch (err) {
        console.error("OCR Error", err);
        statusMsg.innerText = "OCR Failed, skipping.";
    }
}

// ---------------------------------------------------------
// 3D VISUALIZATION (Three.js)
// ---------------------------------------------------------

function init3D() {
    const container = document.getElementById('canvas-3d-container');

    // Scene
    scene = new THREE.Scene();

    // Camera
    camera = new THREE.PerspectiveCamera(75, container.clientWidth / container.clientHeight, 0.1, 5000);
    camera.position.set(0, -500, 500); // Top-down angled view
    camera.up.set(0, 0, 1); // Z is up

    // Renderer
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
    renderer.setSize(container.clientWidth, container.clientHeight);
    container.appendChild(renderer.domElement);

    // Controls
    controls = new THREE.OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true;

    // Lights
    const ambientLight = new THREE.AmbientLight(0xffffff, 0.4);
    scene.add(ambientLight);

    const dirLight = new THREE.DirectionalLight(0xffffff, 0.8);
    dirLight.position.set(100, -100, 200);
    scene.add(dirLight);

    // Grid Helper
    const gridHelper = new THREE.GridHelper(2000, 50, 0x444444, 0x222222);
    gridHelper.rotation.x = Math.PI / 2;
    scene.add(gridHelper);

    // Animation Loop
    function animate() {
        requestAnimationFrame(animate);
        controls.update();
        renderer.render(scene, camera);
    }
    animate();

    // Handle Window Resize
    window.addEventListener('resize', () => {
        camera.aspect = container.clientWidth / container.clientHeight;
        camera.updateProjectionMatrix();
        renderer.setSize(container.clientWidth, container.clientHeight);
    });
}

function generate3DModel(walls) {
    if (!scene) return;

    // Clear previous meshes (except lights/grid)
    scene.children = scene.children.filter(child =>
        child.isLight || child.isGridHelper
    );

    // Determine center to center the model
    let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;

    // Convert to meters using pixelsPerMeter
    const SCALE = 10 / pixelsPerMeter; // 10 ThreeJS units = 1 meter approx for better visuals

    // Helper to scale
    const s = (val) => val * SCALE;

    walls.forEach(wall => {
        const shape = new THREE.Shape();
        if (wall.length < 3) return;

        shape.moveTo(s(wall[0].x), s(-wall[0].y)); // Flip Y to match canvas coords

        // Bounding box calc (Scaled)
        minX = Math.min(minX, s(wall[0].x));
        maxX = Math.max(maxX, s(wall[0].x));
        minY = Math.min(minY, s(-wall[0].y));
        maxY = Math.max(maxY, s(-wall[0].y));

        for (let i = 1; i < wall.length; i++) {
            shape.lineTo(s(wall[i].x), s(-wall[i].y));

            minX = Math.min(minX, s(wall[i].x));
            maxX = Math.max(maxX, s(wall[i].x));
            minY = Math.min(minY, s(-wall[i].y));
            maxY = Math.max(maxY, s(-wall[i].y));
        }
        shape.lineTo(s(wall[0].x), s(-wall[0].y)); // Close shape

        const extrudeSettings = {
            steps: 2,
            depth: (wallHeight / 100) * 10, // cm -> meters -> ThreeJS units
            bevelEnabled: false
        };

        const geometry = new THREE.ExtrudeGeometry(shape, extrudeSettings);
        const material = new THREE.MeshLambertMaterial({ color: 0x6366f1 });
        const mesh = new THREE.Mesh(geometry, material);

        scene.add(mesh);
    });

    // Center Camera logic
    if (minX !== Infinity) {
        const centerX = (minX + maxX) / 2;
        const centerY = (minY + maxY) / 2;
        const width = maxX - minX;
        const height = maxY - minY;

        controls.target.set(centerX, centerY, 0);
        camera.position.set(centerX, centerY - Math.max(width, height), Math.max(width, height) * 0.8);
        controls.update();
    }

    statusMsg.innerText = "3D Model Generated!";
}

// Initialize 3D scene on load
init3D();
