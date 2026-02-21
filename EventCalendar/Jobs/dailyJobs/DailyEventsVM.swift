//
//  DailyEventsVM.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/23/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxCocoa
import RxSwift

class DailyEventsVM: BaseVM {
    
    // MARK: - Variable
    var eventList = [CalendarEvent]()
    
    var monthlyViewSelected = BehaviorRelay<Bool>(value: false)
    
    var weeklyViewSelected = BehaviorRelay<Bool>(value: false)
    
    var currentDay  = BehaviorSubject<Date>(value: Date())
    
    let formatter = DateFormatter()

    func loadJson(filename fileName: String) -> [TimeBlock]? {
        if let url = Bundle.main.url(forResource: fileName, withExtension: "json") {
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let jsonData = try decoder.decode([TimeBlock].self, from: data)
                return jsonData
            } catch {
                print("error:\(error)")
            }
        }
        return nil
    }
    
    func fillEmptySlots(eventList : [CalendarEvent]) -> [DailyEvent]{
         formatter.dateFormat =  "HH:mm"
         var filledEventList = [DailyEvent]()
               
               for (index, event) in eventList.enumerated() {
                   if(index != 0){
                       let previousEvent = eventList[index - 1]
                       let currentEvent = event
                    let blockCount = caculateBlocks(start: previousEvent.endTimeString!, end: currentEvent.startTimeString!)
                    filledEventList.append(DailyEvent(event: previousEvent, time: previousEvent.startTimeString, isEmpty: false))
                       if(blockCount > 0){
                           var newTime = formatter.date(from: previousEvent.endTimeString!)
                           for index2 in 1...blockCount {
                               newTime?.addTimeInterval(TimeInterval(1800 * (index2 - 1)))
                               filledEventList.append(DailyEvent(event: nil, time: formatter.string(from: newTime!), isEmpty: true))
                           }
                       }
                       
                       if(eventList.count == index + 1){
                            filledEventList.append(DailyEvent(event: currentEvent, time: currentEvent.startTimeString, isEmpty: false))
                       }
                   }
               }
        
        return filledEventList
    }
    
    func getBaseSlots(eventList: [CalendarEvent]) -> [DailyEvent] {
        formatter.dateFormat = "HH:mm"
        var filledEventList = [DailyEvent]()
        guard let firstEvent = eventList.first,
              let lastEvent = eventList.last,
              let startStr = firstEvent.startTimeString,
              let endStr = lastEvent.endTimeString else {
            return filledEventList
        }
        let blockCount = caculateBlocks(start: startStr, end: endStr)
        if blockCount > 0, var newTime = formatter.date(from: startStr) {
            for _ in 1...blockCount {
                filledEventList.append(DailyEvent(event: nil, time: formatter.string(from: newTime), isEmpty: true))
                newTime.addTimeInterval(TimeInterval(1800))
            }
        }
        return filledEventList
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

    func caculateBlocks(start: String, end: String) -> Int {

            let date1 = formatter.date(from: start)
            let date2 = formatter.date(from: end)
            
            let elapsedTime = date2!.timeIntervalSince(date1!)
        
            let halfhours = floor(elapsedTime / 60 / 30)
        
        return  halfhours < 15 ? 15 :  Int(halfhours + 1)
    }
    
}


// MARK: - timeBlock
struct TimeBlock: Codable {
    let time: String
}


// MARK: - DailyEvent
struct DailyEvent {
    var event : CalendarEvent?
    var time : String?
    var isEmpty : Bool = true
}
