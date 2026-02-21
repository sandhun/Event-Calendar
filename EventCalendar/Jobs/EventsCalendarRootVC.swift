//
//  EventsCalendarRootViewController.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-18.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxCocoa
import RxSwift

class EventsCalendarRootVC: BaseVC {
    
    @IBOutlet weak var containerView: UIView!
    
    var rightButton : UIBarButtonItem!
    
    var selectedDate = Date()
    
    
    //MARK: variables
    let bag = DisposeBag()
    var currentView = UIView()
    var selectedControllerIndex = 0
    var isCalendarViewHide = true
    
    var monthlySelectedDate = Date()
    var monthlySelectedEventList = [CalendarEvent]()

    override func viewDidLoad() {
        super.viewDidLoad()
        rightButton = UIBarButtonItem(image: UIImage(named: "ic_quotes"), style: .plain, target: self, action: #selector(self.goToCalendar))
        rightButton.tintColor = .white
        self.navigationItem.rightBarButtonItem  = rightButton
        let mode: ViewMode = selectedControllerIndex == 0 ? .daily : (selectedControllerIndex == 1 ? .weekly : .monthly)
        setVC(with: makeCalendarConfiguration(mode: mode, date: selectedDate, events: addEventsToTable()))
    }
    
    
    func addCalendar(isHide: Bool)  {
        if isCalendarViewHide{
            self.setBackgroundImageForNavigationBar(with: #imageLiteral(resourceName: "bg_img_topnavbar"))
            self.changeMenuButtonColor(color: .white)
            rightButton.tintColor = .white
            
            let textAttributes: [NSAttributedString.Key: Any] = [
                .foregroundColor: UIColor(rgb: 0xffffff),
                .font: UIFont.openSans(size: 17, weight: .bold)
            ]
            navigationController?.navigationBar.titleTextAttributes = textAttributes
            
        }else{
            self.setBackgroundImageForNavigationBar(with: UIImage(named: "bg_img_white_topnavbar")!)
            self.changeMenuButtonColor(color: .black)
            rightButton.tintColor = .black
            
            let textAttributes: [NSAttributedString.Key: Any] = [
                .foregroundColor: UIColor(rgb: 0x333333),
                .font: UIFont.openSans(size: 17, weight: .bold)
            ]
            navigationController?.navigationBar.titleTextAttributes = textAttributes
        }
    
    }
    
    @objc func goToCalendar()  {
        isCalendarViewHide = !isCalendarViewHide
        addCalendar(isHide: isCalendarViewHide)
//        performSegue(withIdentifier: "toDatePickerViewSegue", sender: nil)
    }
    
    /// Single place for calendar configuration (daily, weekly, monthly). Shared callbacks.
    private func makeCalendarConfiguration(mode: ViewMode, date: Date, events: [CalendarEvent] = []) -> EventsCalendarConfiguration {
        EventsCalendarConfiguration(
            mode: mode,
            date: date,
            events: events,
            onViewModeChange: { [weak self] newMode in
                guard let self = self else { return }
                self.setVC(with: self.makeCalendarConfiguration(mode: newMode, date: self.selectedDate, events: self.addEventsToTable()))
            },
            onDateChange: { [weak self] date in
                self?.selectedDate = date
                self?.title = date.monthString()
            }
        )
    }

    /// One method to show daily, weekly, or monthly view. Uses common EventsCalendarConfiguration.
    private func setVC(with config: EventsCalendarConfiguration) {
        selectedControllerIndex = config.mode == .daily ? 0 : (config.mode == .weekly ? 1 : 2)
        selectedDate = config.date

        let vc: UIViewController
        switch config.mode {
        case .daily:
            vc = DailyEventsVC.create(with: config)
        case .weekly:
            vc = WeeklyEventsVC.create(with: config)
        case .monthly:
            let monthlyVC = MonthlyEventsVC.create(with: config)
            monthlyVC.dateChanged.subscribe { [weak self] event in
                if event.element == true {
                    self?.selectedDate = monthlyVC.today.value
                    self?.title = self?.selectedDate.monthString()
                }
            }.disposed(by: bag)
            monthlyVC.vm.selectedDate.subscribe { [weak self] event in
                self?.monthlySelectedDate = event.element?.date ?? Date()
                self?.monthlySelectedEventList = event.element?.events ?? []
                self?.selectedDate = event.element?.date ?? Date()
            }.disposed(by: bag)
            vc = monthlyVC
        }

        setBackgroundImageForNavigationBar(with: #imageLiteral(resourceName: "bg_img_topnavbar"))
        changeMenuButtonColor(color: .white)
        rightButton.tintColor = .white
        title = config.date.monthString()
        let textAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(rgb: 0xffffff),
            .font: UIFont.openSans(size: 17, weight: .bold)
        ]
        navigationController?.navigationBar.titleTextAttributes = textAttributes

        currentView.removeFromSuperview()
        containerView.addSubview(vc.view)
        vc.view.frame = CGRect(x: 0, y: 0, width: containerView.frame.width, height: containerView.frame.height)
        vc.willMove(toParent: self)
        addChild(vc)
        vc.didMove(toParent: self)
        currentView = vc.view
    }

    /// Called when opening daily from monthly (e.g. user taps a day in month view).
    func goToDailyCalendar() {
        selectedDate = monthlySelectedDate
        setVC(with: makeCalendarConfiguration(mode: .daily, date: monthlySelectedDate, events: monthlySelectedEventList))
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        self.changeMenuButtonColor(color: .white)
        self.setBackgroundImageForNavigationBar(with: #imageLiteral(resourceName: "bg_img_topnavbar"))
    }


    func addEventsToTable() -> [CalendarEvent] {
        
         let day = Date()

        let event1 = CalendarEvent(eventId: "1", bookingDate: day, startTime: day.at(timeHHMM: "06:00")!, endTime: day.at(timeHHMM: "07:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Inprogress.rawValue)
        let event2 = CalendarEvent(eventId: "2", bookingDate: day, startTime: day.at(timeHHMM: "08:00")!, endTime: day.at(timeHHMM: "09:00")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)
        let event3 = CalendarEvent(eventId: "3", bookingDate: day, startTime: day.at(timeHHMM: "08:30")!, endTime: day.at(timeHHMM: "10:00")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event5 = CalendarEvent(eventId: "5", bookingDate: day, startTime: day.at(timeHHMM: "08:30")!, endTime: day.at(timeHHMM: "10:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Inprogress.rawValue)
        let event6 = CalendarEvent(eventId: "6", bookingDate: day, startTime: day.at(timeHHMM: "08:30")!, endTime: day.at(timeHHMM: "11:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Completed.rawValue)
        let event4 = CalendarEvent(eventId: "4", bookingDate: day, startTime: day.at(timeHHMM: "11:00")!, endTime: day.at(timeHHMM: "14:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)
        let event7 = CalendarEvent(eventId: "7", bookingDate: day, startTime: day.at(timeHHMM: "15:00")!, endTime: day.at(timeHHMM: "17:30")!, title: "Colin", subtitle: "Wallace", location: "19 Centreview Court", latitude: nil, longitude: nil, status: EventStatus.Upcoming.rawValue)

        let eventList = [event1, event2, event3, event5, event6, event4, event7]
        return eventList
    }
}
