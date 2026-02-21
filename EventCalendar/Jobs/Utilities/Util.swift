import Foundation
import UIKit

struct Util {
    
    static let shared = Util()
    
    
    func secondsToMinutesSeconds (seconds : Int) -> (Int, Int) {
        return ((seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    //=================
    // DateFormatters
    //=================
    private var timeFormatterUTC: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        return formatter
    }()
    //===================
    //date only format
    //===================
    var dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd "
        return formatter
    }()
    //=============================
    //show date and month format
    //=============================
    var dateMonthFormatter : DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM"
        return formatter
    }()
    
    var dateTimeFormatterUTC: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        return formatter
    }()
    //====================================
    //backend date comes as this format
    //====================================
    var dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.000000"
        return formatter
    }()
    //=======================
    //date with month Name
    //=======================
    var dateWithMonthName: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy MMM dd"
        return formatter
    }()
    //=============================
    //date with month name revese
    //=============================
    var dateWithMonthNameReverse: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter
    }()

    //==================
    //date with words
    //==================
    func dateWithWords(str: String) -> String {
        let seperatedDateArr = str.components(separatedBy: "-")
        let year = seperatedDateArr[0]
        let month = seperatedDateArr[1]
        let day = seperatedDateArr[2]
        
        let dateDividedByTen = Int(day) ?? 0 % 10
        var appendDayTxt = ""
        var appendMonthText = ""
        switch dateDividedByTen {
        case 1:
            appendDayTxt = "st"
        case 2:
            appendDayTxt = "nd"
        case 3:
            appendDayTxt = "rd"
        default:
            appendDayTxt = "th"
        }
        switch month {
        case "01":
            appendMonthText = "January"
        case "02":
            appendMonthText = "February"
        case "03":
            appendMonthText = "March"
        case "04":
            appendMonthText = "April"
            
        case "05":
            appendMonthText = "May"
        case "06":
            appendMonthText = "June"
        case "07":
            appendMonthText = "July"
        case "08":
            appendMonthText = "August"
        case "09":
            appendMonthText = "September"
        case "10":
            appendMonthText = "October"
        case "11":
            appendMonthText = "November"
        case "12":
            appendMonthText = "December"
        default:
            break
        }
        return "\(day)\(appendDayTxt) \(appendMonthText) \(year)"
    }
    
    //==================
    //String to date
    //==================
    func stringToDate(str: String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = dateFormatter.date(from: str) else {return Date()}
        return date
    }
    //===============
    // Validations
    //===============
    func isValidEmail(_ email: String) -> Bool {
        if email.isEmpty {
            return false
        } else {
            let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            
            let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
            return emailTest.evaluate(with: email)
        }
    }
    //===========================================================
    // This function is used to check the phone number validity
    //===========================================================
    func isValidPhoneNumber(phone: String?) -> Bool {
        let charcterSet  = NSCharacterSet(charactersIn: "+0123456789").inverted
        let inputString = phone?.components(separatedBy: charcterSet)
        let filtered = inputString?.joined(separator: "")
        return (phone == filtered) && ((filtered!.count) > 5) && ((filtered!.count) < 15)
    }

    
    static var deviceId: String {
        return UIDevice.current.identifierForVendor!.uuidString
    }
    
    static func hourFormatToLocal(_ time: String)-> String{
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"

        let date = dateFormatter.date(from: time)
        dateFormatter.dateFormat = "h:mm a"
        let date12 = dateFormatter.string(from: date!)
        return date12
    }
    
}
