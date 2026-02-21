//
//  MonthlyEventsVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/28/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxCocoa
import RxSwift

class MonthlyEventsVC: BaseVC {
    
    // MARK: - Variables
    let bag = DisposeBag()
    let vm = MonthlyEventsVM()
    
//    var today = Date()
    
    let today = BehaviorRelay<Date>(value: Date())
    var dateChanged = BehaviorRelay<Bool>(value: false)

    /// When set, events are loaded only from config (same as DailyEventsVC).
    var configuration: EventsCalendarConfiguration?

    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var prev: UIButton!
    @IBOutlet weak var nxt: UIButton!
    @IBOutlet weak var monthlyJobsCollection: UICollectionView! {
        didSet{
            monthlyJobsCollection.rx.setDelegate(self).disposed(by: bag)
                monthlyJobsCollection.delegate = self
            monthlyJobsCollection.allowsSelection = true
        }
    }
    
    @IBOutlet weak var btnDailyView: UIButton!
    @IBOutlet weak var btnWeeklyView: UIButton!
    @IBOutlet weak var btnMonthlyView: UIButton!
    
    @IBOutlet weak var lblToday: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addObservers()
        self.vm.setDateFormat(format: "yyyyMMdd")
 
        loadFromConfiguration()
        
    }
    
    func setupUI() {
        topView.layer.cornerRadius = 20
        topView.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        self.setBackgroundImageForNavigationBar(with: UIImage(named: "bg_img_white_topnavbar")!)
        topView.addShadow()
        updateTitle()
    }
    
    func updateTitle(){
        today.accept(today.value)
    }
    
    func addObservers() {
        vm.callendarDayList.asObservable().bind(to: self.monthlyJobsCollection.rx.items(cellIdentifier: "monthlyCell", cellType: MonthlyEventCVCell.self)) {[weak self] row, data, cell in
               cell.configureCell(with: data)
            cell.monthlyCellProtocol = self

           }.disposed(by: bag)
        
           prev.rx.tap.subscribe(){[weak self] event in
            self?.today.accept(Calendar.current.date(byAdding: .month, value: -1, to: self!.today.value)!)
            self?.monthChanged()
           }.disposed(by: bag)
            
            nxt.rx.tap.subscribe(){[weak self] event in
                self?.today.accept(Calendar.current.date(byAdding: .month, value: 1, to: self!.today.value)!)
                self?.monthChanged()
            }.disposed(by: bag)
        
            btnDailyView.rx.tap.subscribe() {[weak self] event in
                self?.vm.dailyViewSelected.accept(true)
            }.disposed(by: bag)
            
            
            btnWeeklyView.rx.tap.subscribe() {[weak self] event in
                self?.vm.weeklyViewSelected.accept(true)
            }.disposed(by: bag)
            
            btnMonthlyView.rx.tap.subscribe() {[weak self] event in
                
            }.disposed(by: bag)
          
    }
    
    func monthChanged() {
        self.vm.setDateFormat(format: "yyyyMMdd")
        loadFromConfiguration()
        dateChanged.accept(true)
    }
}

extension MonthlyEventsVC {

    /// Create and configure from common calendar configuration (mode must be .monthly when used from root).
    static func create(with config: EventsCalendarConfiguration) -> MonthlyEventsVC {
        let storyboard = UIStoryboard(name: "Jobs", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: String.MonthlyJobsVC) as! MonthlyEventsVC
        vc.configuration = config
        vc.today.accept(config.date)
        if let onViewModeChange = config.onViewModeChange {
            vc.vm.weeklyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.weekly) } }).disposed(by: vc.bag)
            vc.vm.dailyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.daily) } }).disposed(by: vc.bag)
        }
        if let onDateChange = config.onDateChange {
            vc.today.subscribe(onNext: { onDateChange($0) }).disposed(by: vc.bag)
        }
        return vc
    }
}

extension MonthlyEventsVC {

    /// Loads events from configuration for the current month and applies them. Events come only from config.
    private func loadFromConfiguration() {
        updateTitle()
        let eventList: [CalendarEvent]
        if let config = configuration {
            let monthStart = today.value.startOfMonth()
            let monthEnd = today.value.endOfMonth()
            eventList = config.events.filter { event in
                guard let d = event.bookingDate else { return false }
                return d >= monthStart && d <= monthEnd
            }
        } else {
            eventList = []
        }
        applyEvents(eventList)
    }

    /// Applies a list of events to the monthly view (day list + reload).
    private func applyEvents(_ eventList: [CalendarEvent]) {
        vm.eventList = eventList
        vm.setDateFormat(format: "dd/MM/yyyy")
        vm.setupDaysForMonth(month: vm.dateFormatter.string(from: today.value))
        monthlyJobsCollection.reloadData()
    }
}

extension MonthlyEventsVC : UICollectionViewDelegateFlowLayout, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = self.view.frame.width
        let height = collectionView.frame.height
        let cellWidth = width / 7
        let cellHeight = height / 5
        if cellWidth <= 0 || cellHeight <= 0{
            return CGSize(width: 0, height: 0)
        }
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row < vm.callendarDayList.value.count{
            vm.selectedDate.onNext(vm.callendarDayList.value[indexPath.row])
        }
    }
    
    
//    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
//        if !vm.callendarDayList.value[indexPath.row].{
//           return true
//        }
//        return false
//    }
    
}

extension MonthlyEventsVC: MonthlyProtocol{
    func goToDailyCalendar(_ model: MontlyJobsPerDay) {
        vm.selectedDate.onNext(model)
    }
}
