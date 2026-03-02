import Foundation
import SwiftData

@MainActor
enum ProfileService {
    @discardableResult
    static func ensureProfileExists(in context: ModelContext) -> UserProfile {
        let descriptor = FetchDescriptor<UserProfile>()
        if let count = try? context.fetchCount(descriptor), count > 0,
           let existing = try? context.fetch(descriptor).first {
            return existing
        }
        
        let profile = UserProfile()
        context.insert(profile)
        try? context.save()
        return profile
    }
}

