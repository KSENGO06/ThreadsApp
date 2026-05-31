import Foundation

enum ProfileThreadFilter: Int, CaseIterable, Identifiable {
    case threads
    case replise
    
    var title: String {
        switch self {
        case .threads:
            return "Threads"
        case .replise:
            return "Replise"
        }
    }
    var id: Int {return self.rawValue}
}
