import Foundation

extension Array where Element: Identifiable {
    func groupByMinute(dateExtractor: (Element) -> Date) -> [Date: [Element]] {
        let calendar = Calendar.current

        return Dictionary(grouping: self) { element in
            let date = dateExtractor(element)
            return calendar.date(bySetting: .second, value: 0, of: date)!
        }
    }
    
    func groupBy(interval: Int, dateExtractor: (Element) -> Date) -> [[Element]] {
        guard interval > 0 else { return [] }

            let calendar = Calendar.current

            let grouped = Dictionary(grouping: self) { element in
                let date = dateExtractor(element)
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
                
                let roundedSeconds = (components.second ?? 0) / interval * interval

                return calendar.date(from: DateComponents(
                    year: components.year,
                    month: components.month,
                    day: components.day,
                    hour: components.hour,
                    minute: components.minute,
                    second: roundedSeconds
                )) ?? date
            }

            return grouped
                .sorted { $0.key < $1.key }
                .map { $0.value }
    }
}
