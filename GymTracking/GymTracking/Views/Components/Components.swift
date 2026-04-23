import SwiftUI
import WebKit

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.textPrimary)
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .glassCard()
    }
}

// MARK: - Macro Ring View
struct MacroRingView: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let size: CGFloat
    
    private var total: Double { protein + carbs + fat }
    
    var body: some View {
        ZStack {
            Circle().stroke(AppTheme.cardBackgroundLight, lineWidth: size * 0.1)
            if total > 0 {
                Circle()
                    .trim(from: 0, to: (protein + carbs + fat) / total)
                    .stroke(AppTheme.amber, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .trim(from: 0, to: (protein + carbs) / total)
                    .stroke(AppTheme.electricBlue, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .trim(from: 0, to: protein / total)
                    .stroke(AppTheme.neonGreen, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
        }
        .frame(width: size, height: size)
        .animation(.easeInOut(duration: 0.8), value: total)
    }
}

// MARK: - Gradient Button
struct GradientButton: View {
    let title: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title).fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(color)
            Text(title).font(.headline).foregroundStyle(AppTheme.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.textMuted)
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.textSecondary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

// MARK: - Difficulty Badge (Numeric 1-10)
struct DifficultyBadge: View {
    let difficulty: String
    
    private var numericValue: Int {
        Int(difficulty) ?? 5
    }
    
    private var color: Color {
        switch numericValue {
        case 1...3: return AppTheme.neonGreen   // Easy
        case 4...6: return AppTheme.amber       // Medium
        case 7...8: return AppTheme.hotPink     // Hard
        case 9...10: return AppTheme.purple     // Extreme
        default: return AppTheme.textSecondary
        }
    }
    
    private var label: String {
        "\(difficulty)/10"
    }
    
    var body: some View {
        Text(label)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

// MARK: - Exercise Media Preview
enum MediaContentMode {
    case fit
    case fill
}

struct ExerciseMediaView: View {
    let name: String
    let size: CGFloat
    var contentMode: MediaContentMode = .fill
    
    // Cached regex — compiled once, reused across all instances
    private static let slugRegex: NSRegularExpression? = try? NSRegularExpression(pattern: "[^a-z0-9]+", options: [])
    
    private var slug: String {
        let lowerName = name.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let regex = Self.slugRegex {
            let range = NSRange(location: 0, length: lowerName.utf16.count)
            let slug = regex.stringByReplacingMatches(in: lowerName, options: [], range: range, withTemplate: "-")
            return slug.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        }
        
        return lowerName.replacingOccurrences(of: " ", with: "-")
    }
    
    private var mediaInfo: (url: URL, ext: String)? {
        // 1) Try using the explicit mapping from ExerciseLibrary
        if let mappedFilename = ExerciseLibrary.mediaMap[name] {
            let components = mappedFilename.components(separatedBy: ".")
            if components.count >= 2 {
                let base = components.dropLast().joined(separator: ".")
                let ext = components.last!
                
                // Search in exercise_media folder first, then at root
                if let url = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "exercise_media") ??
                             Bundle.main.url(forResource: base, withExtension: ext) {
                    return (url, ext.lowercased())
                }
            }
        }

        // 2) Fallback to slug-based lookup (original logic)
        let extensions = ["gif", "webp", "jpg", "png", "jpeg"]
        for ext in extensions {
            if let url = Bundle.main.url(forResource: slug, withExtension: ext, subdirectory: "exercise_media") ??
                         Bundle.main.url(forResource: slug, withExtension: ext) {
                return (url, ext)
            }
            
            if let indexedURL = ExerciseMediaIndex.url(for: slug, ext: ext) {
                return (indexedURL, ext)
            }
        }
        
        // 3) Simulator fallback: Search source directory directly
        #if targetEnvironment(simulator)
        let sourceFile = URL(fileURLWithPath: #file)
        let projectRoot = sourceFile.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let diskMediaDir = projectRoot.appendingPathComponent("Models/exercise_media")
        
        if let mappedFilename = ExerciseLibrary.mediaMap[name] {
            let diskURL = diskMediaDir.appendingPathComponent(mappedFilename)
            if FileManager.default.fileExists(atPath: diskURL.path) {
                return (diskURL, diskURL.pathExtension.lowercased())
            }
        }
        
        // Slug-based disk search
        for ext in extensions {
            let diskURL = diskMediaDir.appendingPathComponent("\(slug).\(ext)")
            if FileManager.default.fileExists(atPath: diskURL.path) {
                return (diskURL, ext)
            }
        }
        #endif

        return nil
    }
    
    var body: some View {
        Group {
            if let info = mediaInfo {
                let isAnimated = ["gif", "webp"].contains(info.ext)
                if isAnimated {
                    AnimatedMediaView(url: info.url, mimeType: "image/\(info.ext)", contentMode: contentMode)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    if let uiImage = UIImage(contentsOfFile: info.url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: contentMode == .fit ? .fit : .fill)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        Image(systemName: "photo")
                            .foregroundStyle(AppTheme.textMuted)
                    }
                }
            } else {
                ZStack {
                    AppTheme.cardBackgroundLight
                    Text(name.prefix(2).uppercased())
                        .font(.system(size: size * 0.35, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textMuted)
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .frame(width: size, height: size)
        .clipped()
    }
}

private enum ExerciseMediaIndex {
    private static let supportedExtensions = Set(["gif", "webp", "jpg", "png", "jpeg"])
    
    // key = "<slug>.<ext>"
    static let index: [String: URL] = {
        guard let resourceRoot = Bundle.main.resourceURL else { return [:] }
        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(
            at: resourceRoot,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return [:]
        }
        
        var map: [String: URL] = [:]
        for case let fileURL as URL in enumerator {
            let ext = fileURL.pathExtension.lowercased()
            if !supportedExtensions.contains(ext) { continue }
            
            let base = fileURL.deletingPathExtension().lastPathComponent.lowercased()
            map["\(base).\(ext)"] = fileURL
        }
        return map
    }()
    
    static func url(for slug: String, ext: String) -> URL? {
        index["\(slug.lowercased()).\(ext.lowercased())"]
    }
}

struct AnimatedMediaView: UIViewRepresentable {
    let url: URL
    let mimeType: String
    let contentMode: MediaContentMode
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        webView.isUserInteractionEnabled = false // Prevent dragging
        
        let objectFit = contentMode == .fit ? "contain" : "cover"
        // Percent-encode the filename to prevent HTML injection from special characters
        let safeFilename = url.lastPathComponent.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? url.lastPathComponent
        let html = """
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <style>
                body { margin: 0; padding: 0; background: transparent; overflow: hidden; }
                img { width: 100vw; height: 100vh; object-fit: \(objectFit); }
            </style>
        </head>
        <body>
            <img src="\(safeFilename)">
        </body>
        </html>
        """
        
        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - Exercise Preview Sheet
struct ExercisePreviewSheet: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    ExerciseMediaView(name: name, size: 300, contentMode: .fit)
                        .padding(20)
                        .glassCard()
                        .shadow(color: .black.opacity(0.3), radius: 20)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done".localized("en")) { dismiss() }
                        .foregroundStyle(AppTheme.electricBlue)
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
// MARK: - Set Row View
struct SetRow: View {
    let index: Int
    @Binding var reps: String
    @Binding var weight: String
    @Binding var difficulty: String
    let onRemove: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 12) {
            Text("\(index)")
                .font(.caption.bold())
                .foregroundStyle(AppTheme.textMuted)
                .frame(width: 24)
            
            miniInputVStack("Reps", text: $reps)
            miniInputVStack("Weight", text: $weight)
            
            miniInputVStack("1-10", text: $difficulty)
                .frame(width: 50)
            
            if let onRemove = onRemove {
                Button(action: onRemove) {
                    Image(systemName: "trash.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.hotPink.opacity(0.8))
                        .padding(8)
                        .background(AppTheme.hotPink.opacity(0.1))
                        .clipShape(Circle())
                }
            }
        }
    }
    
    private func miniInputVStack(_ label: String, text: Binding<String>) -> some View {
        VStack(spacing: 4) {
            Text(label).font(.system(size: 8, weight: .bold)).foregroundStyle(AppTheme.textMuted).textCase(.uppercase)
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.textPrimary)
                .padding(8)
                .background(AppTheme.cardBackgroundLight)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
