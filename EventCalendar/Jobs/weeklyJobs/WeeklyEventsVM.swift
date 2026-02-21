//
//  WeeklyEventsVM.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-18.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa

class WeeklyEventsVM: BaseVM {

    var monthlyViewSelected = BehaviorRelay<Bool>(value: false)
    
    var dailyViewSelected = BehaviorRelay<Bool>(value: false)
    
    let formatter = DateFormatter()
    
    
    var eventList: [CalendarEvent] = []
    
    var currentDay  = BehaviorSubject<Date>(value: Date())
    
    func getBaseSlots(eventList : [CalendarEvent]) -> [DailyEvent]{
        formatter.dateFormat =  "HH:mm"
        var filledEventList = [DailyEvent]()
        let maxEventTime = eventList.max { (event1, event2) -> Bool in
           return event1.formatetdEndTime() < event2.formatetdEndTime()
        }
        
        let minEventTime = eventList.min { (event1, event2) -> Bool in
           return event1.formatetdStartTime() < event2.formatetdStartTime()
        }
        
        guard let minStart = minEventTime?.startTimeString, let maxEnd = maxEventTime?.endTimeString else { return filledEventList }
        let blockCount = caculateBlocks(start: minStart, end: maxEnd)
        if blockCount > 0, var newTime = formatter.date(from: minStart) {
            for _ in 1...blockCount {
                filledEventList.append(DailyEvent(event: nil, time: formatter.string(from: newTime), isEmpty: true))
                newTime.addTimeInterval(TimeInterval(1800))
            }
        }
        return filledEventList
    }
    
    func caculateBlocks(start : String , end: String) -> Int {
        
        let date1 = formatter.date(from: start)
        let date2 = formatter.date(from: end)
        
        let elapsedTime = date2!.timeIntervalSince(date1!)
        print("elapsedTime", elapsedTime)
        
        let halfhours = floor(elapsedTime / 60 / 30)
        
        return  halfhours < 15 ? 15 :  Int(halfhours + 1)
    }
    
    
    func addEventsToTable() -> [CalendarEvent] {
        let today = Date()
        let tomorrow = today.advanced(by: 86400)

        let event1 = CalendarEvent(eventId: "1", bookingDate: today, startTime: today.at(timeHHMM: "06:00")!, endTime: today.at(timeHHMM: "07:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Inprogress.rawValue)
        let event2 = CalendarEvent(eventId: "2", bookingDate: today, startTime: today.at(timeHHMM: "08:00")!, endTime: today.at(timeHHMM: "09:00")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)
        let event3 = CalendarEvent(eventId: "3", bookingDate: today, startTime: today.at(timeHHMM: "08:30")!, endTime: today.at(timeHHMM: "10:00")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event4 = CalendarEvent(eventId: "4", bookingDate: today, startTime: today.at(timeHHMM: "11:00")!, endTime: today.at(timeHHMM: "14:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event5 = CalendarEvent(eventId: "5", bookingDate: today, startTime: today.at(timeHHMM: "08:30")!, endTime: today.at(timeHHMM: "10:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Inprogress.rawValue)
        let event6 = CalendarEvent(eventId: "6", bookingDate: today, startTime: today.at(timeHHMM: "08:30")!, endTime: today.at(timeHHMM: "11:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)
        let event7 = CalendarEvent(eventId: "7", bookingDate: today, startTime: today.at(timeHHMM: "15:00")!, endTime: today.at(timeHHMM: "17:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event8 = CalendarEvent(eventId: "8", bookingDate: today, startTime: today.at(timeHHMM: "06:00")!, endTime: today.at(timeHHMM: "07:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event9 = CalendarEvent(eventId: "9", bookingDate: today, startTime: today.at(timeHHMM: "09:00")!, endTime: today.at(timeHHMM: "11:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)
        let event10 = CalendarEvent(eventId: "10", bookingDate: tomorrow, startTime: tomorrow.at(timeHHMM: "09:00")!, endTime: tomorrow.at(timeHHMM: "11:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)

        eventList = [event1, event2, event3, event4, event5, event6, event7, event8, event9, event10]
        return eventList
    }

    func getEventDetails(row: Int) -> (String?, String?, String?, String?, String?, String?, String?, String?, String?) {
        let event = eventList[row]
        return (event.eventId,
                event.title,
                event.subtitle,
                event.bookingDateString,
                event.startTimeString,
                event.location,
                event.latitude,
                event.longitude,
                event.status)
    }

}
