import Foundation

struct CSVParser {
    struct ParseResult {
        let headers: [String]
        let rows: [[String: String]]
    }
    
    /// Auto-detects delimiter (tab vs comma) and parses the content
    static func parse(content: String) -> ParseResult {
        let lines = content.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        
        guard let headerLine = lines.first else {
            return ParseResult(headers: [], rows: [])
        }
        
        // Auto-detect: if header contains tabs, use tab delimiter
        let delimiter: Character = headerLine.contains("\t") ? "\t" : ","
        
        let headers = parseRow(headerLine, delimiter: delimiter).map {
            $0.trimmingCharacters(in: .whitespaces).lowercased()
        }
        
        var rows: [[String: String]] = []
        for i in 1..<lines.count {
            let values = parseRow(lines[i], delimiter: delimiter)
            var row: [String: String] = [:]
            for (index, header) in headers.enumerated() {
                if index < values.count {
                    row[header] = values[index].trimmingCharacters(in: .whitespaces)
                }
            }
            rows.append(row)
        }
        
        return ParseResult(headers: headers, rows: rows)
    }
    
    private static func parseRow(_ line: String, delimiter: Character) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false
        
        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == delimiter && !inQuotes {
                fields.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        fields.append(current)
        
        return fields
    }
}
