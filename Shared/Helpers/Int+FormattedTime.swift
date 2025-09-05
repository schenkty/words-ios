extension Int {
    func formattedTime() -> String {
        let minutes = (self / 60) % 60
        let seconds = self % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func formattedTimeDescribtive(withSeconds: Bool) -> String {
        let days = self / 86400
        let hours = (self % 86400) / 3600
        let minutes = (self % 3600) / 60
        let seconds = self % 60
        
        return if days > 0 {
            "\(days)d \(hours)h"
        } else if hours > 0 {
            "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            "\(minutes)m" + (withSeconds ? " \(seconds)s" : "")
        } else {
            "\(seconds)s"
        }
    }
}
