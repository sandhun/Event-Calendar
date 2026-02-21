//
//  MonthlyEventsVM.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/28/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa

class MonthlyEventsVM: BaseVM {
    
    var callendarDayList =  BehaviorRelay<[MontlyJobsPerDay]>(value: [])
    var selectedDate = BehaviorSubject<MontlyJobsPerDay>(value: MontlyJobsPerDay(date: Date(), isThisMonth: true, events: []))
    
    // MARK: - Variable
    var eventList: [CalendarEvent] = []
    var filteredEventList = BehaviorRelay<[CalendarEvent]>(value: [])
    
    
    var weeklyViewSelected = BehaviorRelay<Bool>(value: false)
    var dailyViewSelected = BehaviorRelay<Bool>(value: false)
    
    
    func setupDaysForMonth(month : String){
        let events : [CalendarEvent] = eventList
        
        setDateFormat(format: "dd/MM/yyyy")
        let now = dateFormatter.date(from: month)
        let startOfMonthDate = now!.startOfMonth()
        let endOfMonthDate = now!.endOfMonth()
        
        let iso8601Callendar = Calendar(identifier: .iso8601)
        let components = iso8601Callendar.dateComponents([.weekday], from: startOfMonthDate)
        
        var callendarStart : Date!
        
        if components.weekday == 2 {
            callendarStart = startOfMonthDate
        } else {
            let firstWeek = iso8601Callendar.currentWeekBoundary(date: startOfMonthDate)
            callendarStart = firstWeek?.startOfWeek
        }
        
        let lastweek = iso8601Callendar.currentWeekBoundary(date: endOfMonthDate)
        let callendarEnd = lastweek?.endOfWeek
        
        
        var datesArray = [MontlyJobsPerDay]()
        // MARK: - TODO check this code
        var callendarStartRange : ClosedRange<Date>!
        if(startOfMonthDate != callendarStart){
             callendarStartRange = callendarStart!...prevDay(date: startOfMonthDate)
            
        }else{
             callendarStartRange = callendarStart!...startOfMonthDate
        }
        
        
        let callendarEndRange = endOfMonthDate...callendarEnd!
        
        while callendarStart! < callendarEnd! {
            if(callendarStart != startOfMonthDate && callendarStartRange.contains(callendarStart!) || callendarEndRange.contains(callendarStart!)){
                datesArray.append(MontlyJobsPerDay(date: callendarStart!, isThisMonth: false))
            }else{
                datesArray.append(MontlyJobsPerDay(date: callendarStart!, isThisMonth: true))
            }
            callendarStart = nextDay(date:callendarStart!)
        }
        
        let calendar = Calendar.current
        for event in events {
            guard let eventDate = event.bookingDate else { continue }
            let index = datesArray.firstIndex { calendar.isDate($0.date, inSameDayAs: eventDate) }
            if let index = index{
                let currentData = datesArray[index]
                var currentEvents =  currentData.events
                if(currentEvents == nil){
                    currentEvents = [event]
                }else{
                    currentEvents?.append(event)
                }
                datesArray[index] = MontlyJobsPerDay(date: currentData.date, isThisMonth: currentData.isThisMonth, events: currentEvents)
            }
        }
        
        callendarDayList.accept(datesArray)
        
    }
    
    func nextDay(date: Date) -> Date {
        var dateComponents = DateComponents()
        dateComponents.day = 1
        return Calendar.current.date(byAdding: dateComponents, to: date)!
    }
    
    func prevDay(date: Date) -> Date {
        var dateComponents = DateComponents()
        dateComponents.day = -1
        return Calendar.current.date(byAdding: dateComponents, to: date)!
    }
    
}



struct MontlyJobsPerDay {
    var date : Date
    var isThisMonth = false
    var events : [CalendarEvent]?
}


extension Date {
    
    func startOfMonth() -> Date {
        let interval = Calendar.current.dateInterval(of: .month, for: self)
        return (interval?.start.toLocalTime())!
    }
    
    func endOfMonth() -> Date {
        let interval = Calendar.current.dateInterval(of: .month, for: self)
        return interval!.end.toLocalTime().addingTimeInterval(-86400).toLocalTime()
    }
    
    func toLocalTime() -> Date {
        let timezone    = TimeZone.current
        let seconds     = TimeInterval(timezone.secondsFromGMT(for: self))
        return Date(timeInterval: seconds, since: self)
    }
    
    func month() -> String {
        let dateFormatter  = DateFormatter()
        dateFormatter.dateFormat = "MM"
        return dateFormatter.string(from: self)
    }
    
    func monthString() -> String {
        let dateFormatter  = DateFormatter()
        dateFormatter.dateFormat = "MMM"
        return dateFormatter.string(from: self)
    }
    
    func year() -> Int {
        let dateFormatter  = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        return Int(dateFormatter.string(from: self)) ?? 2020
    }
}

extension Calendar {
    typealias WeekBoundary = (startOfWeek: Date?, endOfWeek: Date?)
    
    func currentWeekBoundary(date : Date) -> WeekBoundary? {
        return weekBoundary(for: date.toLocalTime())
    }
    
    func weekBoundary(for date: Date) -> WeekBoundary? {
        let components = dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        
        guard let startOfWeek = self.date(from: components) else {
            return nil
        }
        
        let endOfWeekOffset = weekdaySymbols.count - 1
        let endOfWeekComponents = DateComponents(day: endOfWeekOffset, hour: 23, minute: 59, second: 59)
        guard let endOfWeek = self.date(byAdding: endOfWeekComponents, to: startOfWeek) else {
            return nil
        }
        
        return (startOfWeek, endOfWeek)
    }
}



