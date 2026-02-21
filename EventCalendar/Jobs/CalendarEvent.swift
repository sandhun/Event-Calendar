//
//  CalendarEvent.swift
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import Foundation

public struct CalendarEventsResponse: Codable {
    var events: [CalendarEvent]?
    
    public init(events: [CalendarEvent]?) {
        self.events = events
    }
    
    public enum CodingKeys: String, CodingKey {
        case events
    }
}

private let calendarEventDateFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "dd/MM/yyyy"
    return f
}()

private let calendarEventTimeFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    return f
}()

// MARK: - Calendar Event
public struct CalendarEvent: Codable {
    var eventId: String?
    /// Calendar day for the event (time component ignored for comparison).
    var bookingDate: Date?
    /// Start date-time (same day as bookingDate, time component used for display/sorting).
    var startTime: Date?
    /// End date-time (same day as bookingDate).
    var endTime: Date?
    var title: String?
    var subtitle: String?
    var location: String?
    var latitude: String?
    var longitude: String?
    var status: String?

    /// For display and API; format "HH:mm".
    public var startTimeString: String? {
        startTime.map { calendarEventTimeFormatter.string(from: $0) }
    }
    /// For display and API; format "HH:mm".
    public var endTimeString: String? {
        endTime.map { calendarEventTimeFormatter.string(from: $0) }
    }
    /// For display/API; format "dd/MM/yyyy".
    public var bookingDateString: String? {
        bookingDate.map { calendarEventDateFormatter.string(from: $0) }
    }

    public var formattedDate: Date { bookingDate ?? Date() }

    public init(eventId: String?, bookingDate: Date?, startTime: Date?, endTime: Date?, title: String?, subtitle: String?, location: String?, latitude: String?, longitude: String?, status: String?) {
        self.eventId = eventId
        self.bookingDate = bookingDate
        self.startTime = startTime
        self.endTime = endTime
        self.title = title
        self.subtitle = subtitle
        self.location = location
        self.latitude = latitude
        self.longitude = longitude
        self.status = status
    }

    public enum CodingKeys: String, CodingKey {
        case eventId = "jobid"
        case bookingDate = "booking_date"
        case startTime = "start_time"
        case endTime = "end_time"
        case title = "customer_first_name"
        case subtitle = "customer_last_name"
        case location = "customer_address"
        case latitude = "install_latitude"
        case longitude = "install_longitude"
        case status
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        eventId = try c.decodeIfPresent(String.self, forKey: .eventId)
        title = try c.decodeIfPresent(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        location = try c.decodeIfPresent(String.self, forKey: .location)
        latitude = try c.decodeIfPresent(String.self, forKey: .latitude)
        longitude = try c.decodeIfPresent(String.self, forKey: .longitude)
        status = try c.decodeIfPresent(String.self, forKey: .status)

        let dateOnlyFormatter = DateFormatter()
        dateOnlyFormatter.dateFormat = "yyyy-MM-dd"
        let dateOnlyFormatterAlt = DateFormatter()
        dateOnlyFormatterAlt.dateFormat = "dd/MM/yyyy"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"

        var decodedDate: Date?
        if let dateStr = try c.decodeIfPresent(String.self, forKey: .bookingDate) {
            let cleaned = dateStr.replacingOccurrences(of: "\\/", with: "/")
            decodedDate = dateOnlyFormatter.date(from: cleaned)
                ?? dateOnlyFormatterAlt.date(from: cleaned)
        }
        bookingDate = decodedDate

        let refDate = decodedDate ?? Date()
        let calendar = Calendar.current

        if let startStr = try c.decodeIfPresent(String.self, forKey: .startTime),
           let t = timeFormatter.date(from: startStr) {
            let comps = calendar.dateComponents([.hour, .minute], from: t)
            startTime = calendar.date(bySettingHour: comps.hour ?? 0, minute: comps.minute ?? 0, second: 0, of: refDate)
        } else {
            startTime = nil
        }
        if let endStr = try c.decodeIfPresent(String.self, forKey: .endTime),
           let t = timeFormatter.date(from: endStr) {
            let comps = calendar.dateComponents([.hour, .minute], from: t)
            endTime = calendar.date(bySettingHour: comps.hour ?? 0, minute: comps.minute ?? 0, second: 0, of: refDate)
        } else {
            endTime = nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(eventId, forKey: .eventId)
        try c.encodeIfPresent(bookingDateString, forKey: .bookingDate)
        try c.encodeIfPresent(startTimeString, forKey: .startTime)
        try c.encodeIfPresent(endTimeString, forKey: .endTime)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(location, forKey: .location)
        try c.encodeIfPresent(latitude, forKey: .latitude)
        try c.encodeIfPresent(longitude, forKey: .longitude)
        try c.encodeIfPresent(status, forKey: .status)
    }

    func caculateBlocks() -> Int {
        guard let start = startTime, let end = endTime else { return 0 }
        let elapsed = end.timeIntervalSince(start)
        let halfhours = floor(elapsed / 60 / 30)
        return Int(halfhours)
    }

    func formatetdDate() -> Date { bookingDate ?? Date() }
    func formatetdStartTime() -> Date { startTime ?? Date() }
    func formatetdEndTime() -> Date { endTime ?? Date() }
}

// MARK: - Date + time helper for CalendarEvent
extension Date {
    /// Returns this date with the time set from "HH:mm" string (e.g. "09:30").
    public func at(timeHHMM: String) -> Date? {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        guard let t = f.date(from: timeHHMM) else { return nil }
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute], from: t)
        return cal.date(bySettingHour: comps.hour ?? 0, minute: comps.minute ?? 0, second: 0, of: self)
    }
}


// MARK: - Photo Upload Response
public struct PhotoUploadResponse: Codable {
    let jobid: Int
    let photo: [PhotoUploaded]
}

// MARK: - Photo
struct PhotoUploaded: Codable {
    let imageID, imageComments, imageCategory: String?
    let imageURL: String?
    let imageName: String?

    enum CodingKeys: String, CodingKey {
        case imageID = "image_id"
        case imageComments = "image_comments"
        case imageCategory = "image_category"
        case imageURL = "image_url"
        case imageName = "image_name"
    }
}


// MARK: - Welcome
struct PhotoUploadRequest: Codable {
    let jobid: String
    let photo: [PhotoToUpload]
    
    var asDictionary : [String:Any] {
             let mirror = Mirror(reflecting: self)
             let dict = Dictionary(uniqueKeysWithValues: mirror.children.lazy.map({ (label:String?, value:Any) -> (String, Any)? in
               guard let label = label else { return nil }
               return (label, value)
             }).compactMap { $0 })
             return dict
    }
}

// MARK: - Photo
struct PhotoToUpload: Codable {
    let imageID, imageComments, imageCategory, imageURL: String
    let imageName, imageData, prdID: String

    enum CodingKeys: String, CodingKey {
        case imageID = "image_id"
        case imageComments = "image_comments"
        case imageCategory = "image_category"
        case imageURL = "image_url"
        case imageName = "image_name"
        case imageData = "image_data"
        case prdID = "prd_id"
    }
    
}

// MARK: - photo delete
public struct PhotoDeleteResponse: Codable {
    let message: String
}



// MARK: - Quality Question
public struct QualityQuestion: Codable {
    let questionID, question, isyesno, sortOrder: String
    var answer: String?

    enum CodingKeys: String, CodingKey {
        case questionID = "question_id"
        case question, isyesno
        case sortOrder = "sort_order"
        case answer
    }
}


// MARK: - AnsweredQuestion
struct AnsweredQuestion: Codable {
    let questionID, answer: String

    enum CodingKeys: String, CodingKey {
        case questionID = "question_id"
        case answer
    }
}

// MARK: - Welcome
struct QuestionUpdateRequest: Codable {
    let jobid: Int
    let questions: [AnsweredQuestion]
    
    var asDictionary : [String:Any] {
               let mirror = Mirror(reflecting: self)
               let dict = Dictionary(uniqueKeysWithValues: mirror.children.lazy.map({ (label:String?, value:Any) -> (String, Any)? in
                 guard let label = label else { return nil }
                 return (label, value)
               }).compactMap { $0 })
               return dict
      }
}


// MARK: - updateAnswersResponse
public struct GenaricResponse: Codable {
    let message: String
}



// MARK: - Job Payment
public struct JobPaymentResponse: Codable {
    let jobid, totalAmount: String
    let totalPaid : String?

    enum CodingKeys: String, CodingKey {
        case jobid
        case totalPaid = "total_paid"
        case totalAmount = "total_amount"
    }
}

