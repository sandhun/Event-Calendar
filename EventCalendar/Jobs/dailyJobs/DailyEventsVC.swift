//
//  DailyEventsVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/23/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa
import MapKit


fileprivate var dayEventList = [DailyEvent]()
fileprivate var conntentHeigh : CGFloat = 0
fileprivate var conntentWidth : CGFloat = 250 + 84

class DailyEventsVC: BaseVC {

    @IBOutlet weak var dailyJobsCollection: UICollectionView! {
        didSet{
            dailyJobsCollection.dataSource = self
            dailyJobsCollection.delegate = self
            //            dailyJobsCollection.rx.setDelegate(self).disposed(by: bag)
        }
    }
    
    // MARK: - Outlets
    @IBOutlet weak var lblToday: UILabel!
    @IBOutlet weak var btnNextDay: UIButton!
    @IBOutlet weak var btnPreviousDay: UIButton!
    @IBOutlet weak var btnDailyView: UIButton!
    @IBOutlet weak var btnWeeklyView: UIButton!
    @IBOutlet weak var btnMonthlyView: UIButton!
    @IBOutlet weak var lblDate: UILabel!
    
    // MARK: - PopUpView
    @IBOutlet weak var jobPopUpView: UIView!
    @IBOutlet weak var btnClose: UIButton!
    @IBOutlet weak var btnJobDetails: UIButton!
    @IBOutlet weak var lblCustomerName: UILabel!
    @IBOutlet weak var lblJobDateTime: UILabel!
    @IBOutlet weak var lblJobLocation: UILabel!
    @IBOutlet weak var lblEventStatus: UILabel!
    
    @IBOutlet weak var mapBtn: UIButton!
    
    // MARK: - Variables
    let bag = DisposeBag()
    let vm = DailyEventsVM()
    
    /// Common calendar configuration (set when created via create(with:)).
    var configuration: EventsCalendarConfiguration?
    
    var timeSlotsCount = 0
    
    let formatter = DateFormatter()
    
    var selectedJobIndex = 0

    var today : Date = Date()
    let jobDateFormatter = DateFormatter()
    
    var selectedLatitude = "0.0"
    var selectedLongitude = "0.0"
    
    var dateChanged = BehaviorRelay<Bool>(value: false)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        adObservers()
        if configuration != nil {
            loadFromConfiguration()
        }
    }
    
    
//    func jobsForTheDay() -> [Date] {
//        let now = Date()
//        var currentDate = previousMonth(date: now)
//        var datesArray = [Date]()
//
//        while currentDate < now {
//            datesArray.append(currentDate)
//            currentDate = nextDay(date:currentDate)
//        }
//        print("result: \(datesArray)")
//        return datesArray
//    }

    func nextDay(date: Date) -> Date {
        var dateComponents = DateComponents()
        dateComponents.day = 1
        return Calendar.current.date(byAdding: .day, value: 1, to: date)!
    }

    func previousDay(date: Date) -> Date {
        var dateComponents = DateComponents()
        dateComponents.day = -1
        return Calendar.current.date(byAdding: .day, value: -1, to: date)!
    }
    
    
    func setupUI() {
        self.setBackgroundImageForNavigationBar(with: #imageLiteral(resourceName: "bg_img_topnavbar"))
        dailyJobsCollection.register(UINib(nibName: "DailyEventCVC", bundle: nil), forCellWithReuseIdentifier: "DailyEventCell")
        dailyJobsCollection.register(UINib(nibName: "DailyTimeCVC", bundle: nil), forCellWithReuseIdentifier: "DailyTimeCell")
        do {
            self.vm.dateFormatter.dateFormat = "d, EEEE"
            self.lblToday.text = vm.dateFormatter.string(from: try vm.currentDay.value())
            self.vm.dateFormatter.dateFormat = try vm.currentDay.value().dateFormatWithSuffix()
            lblDate.text = self.vm.dateFormatter.string(from: try vm.currentDay.value())
        } catch {
            print(error)
        }
        let gradient: CAGradientLayer = CAGradientLayer()
        gradient.colors = [UIColor(rgb: 0x0aadd9).withAlphaComponent(0.19).cgColor, UIColor(rgb: 0xc1d8f4).withAlphaComponent(0.19).cgColor]
        gradient.locations = [0.0 , 1.0]
        gradient.frame = CGRect(x: 0.0, y: 0.0, width: self.view.frame.size.width, height: self.view.frame.size.height)

        self.view.layer.insertSublayer(gradient, at: 0)
        
        let layout = dailyJobsCollection.collectionViewLayout as! CollectionViewOverlappingLayout
        layout.delegate = self
    }

    
    func adObservers() {
    
        btnNextDay.rx.tap.subscribe(){ [weak self]  event in
            self?.nextDayPressed()
        }.disposed(by: bag)
        
        btnPreviousDay.rx.tap.subscribe(){ [weak self]  event in
            self?.prevDayPressed()
        }.disposed(by: bag)
        
        btnClose.rx.tap.subscribe() {[weak self] event in
            self?.removeBluredView()
            self?.jobPopUpView.removeFromSuperview()
            self?.dailyJobsCollection.isUserInteractionEnabled = true
        }.disposed(by: bag)
        
        vm.currentDay.subscribe(){[weak self] value in
            guard let self = self, let date = value.element else { return }
            self.today = date
            self.vm.dateFormatter.dateFormat = "yyyyMMdd"
            let dateString = self.vm.dateFormatter.string(from: date)
            if let config = self.configuration {
                self.applyEvents(self.eventsFromConfig(for: date))
            } else {
                self.applyEvents([])
            }
        }.disposed(by: bag)
        
        btnDailyView.rx.tap.subscribe() {[weak self] event in
           
        }.disposed(by: bag)
        
        mapBtn.rx.tap.subscribe(){[weak self] event in
            self?.openMapForPlace()
        }.disposed(by: bag)
        
        btnWeeklyView.rx.tap.subscribe() {[weak self] event in
            self?.vm.weeklyViewSelected.accept(true)
        }.disposed(by: bag)
        
        btnMonthlyView.rx.tap.subscribe() {[weak self] event in
            self?.vm.monthlyViewSelected.accept(true)
        }.disposed(by: bag)
        
        btnJobDetails.rx.tap.subscribe(){[weak self] event in
            self?.dailyJobsCollection.isUserInteractionEnabled = true
           
            
        }.disposed(by: bag)
        
    }
    
    
    
    func showJobPopup(indexPath :  IndexPath)  {
        selectedJobIndex = indexPath.row - timeSlotsCount
        dailyJobsCollection.isUserInteractionEnabled = false
        
        let job = vm.getEventDetails(row: selectedJobIndex)
        if(job.0 != nil){
            addBluredView()
            self.view.addSubview(jobPopUpView)
            self.jobPopUpView.center = view.center
            
            let guide = view.safeAreaLayoutGuide
            jobPopUpView!.translatesAutoresizingMaskIntoConstraints = false
            jobPopUpView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: view.bounds.width/10).isActive = true
            jobPopUpView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -(view.bounds.width/10)).isActive = true
            jobPopUpView!.heightAnchor.constraint(equalTo: guide.heightAnchor, multiplier: 0.27).isActive = true
            jobPopUpView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 0).isActive = true
            
            lblCustomerName.text = ("\(job.0 ?? "") - \(job.1 ?? "") \(job.2 ?? "")")
            
            var date = Date()
            
            jobDateFormatter.dateFormat = "MM/dd/yyyy"
            date = jobDateFormatter.date(from: job.3 ?? "\(Date())") ?? Date()
            jobDateFormatter.dateFormat = "dd/MM/yyyy"
            let jobDate = jobDateFormatter.string(from: date)
            
            jobDateFormatter.dateFormat = "HH:mm"
            date = jobDateFormatter.date(from: job.4 ?? "\(Date())")!
            jobDateFormatter.dateFormat = "hh:mm a"
            let startTime = jobDateFormatter.string(from: date)
            
            lblJobDateTime.text = "\(jobDate) - \(startTime)"
            lblJobLocation.text = job.5
            selectedLatitude = job.6 ?? "0.0"
            selectedLongitude = job.7 ?? "0.0"
            
            let latitude = Double(selectedLatitude)
            let longitude = Double(selectedLongitude)
            
            let latitudeString = "\(latitude!*10000/10000)"
            let longitudeString = "\(longitude!*10000/10000)"
            
            if latitudeString == "0.0", longitudeString == "0.0"{
                mapBtn.isHidden = true
            }else{
                mapBtn.isHidden = false
            }
            
            setEventStatus(status: job.8 ?? "status")
            
        }
    }
    
    func setEventStatus(status: String){
        switch EventStatus(rawValue: status) {
        case .Inprogress:
            let statusString = "In Progress"
            let color = UIColor.jobStatusInprogressColor
            let statusAttribute = [ NSAttributedString.Key.foregroundColor: color ]
            let statusAttrString = NSAttributedString(string: statusString, attributes: statusAttribute)
            lblEventStatus.attributedText = statusAttrString
            break

        case .Upcoming:
            let statusString = "Upcoming"
            let color = UIColor.jobStatusUpcomingColor
            let statusAttribute = [ NSAttributedString.Key.foregroundColor: color ]
            let statusAttrString = NSAttributedString(string: statusString, attributes: statusAttribute)
            lblEventStatus.attributedText = statusAttrString
            break
            
        case .Completed, .Invoiced:
            let statusString = "Completed"
            let color = UIColor.jobStatusCompletedColor
            let statusAttribute = [ NSAttributedString.Key.foregroundColor: color ]
            let statusAttrString = NSAttributedString(string: statusString, attributes: statusAttribute)
            lblEventStatus.attributedText = statusAttrString
            break
            
        default:
            lblEventStatus.text = "status"
            break
        }
    }
    
    func openMapForPlace() {

        let lat = Double(selectedLatitude)
        let long = Double(selectedLongitude)
        let latitude: CLLocationDegrees = lat ?? 0.0
        let longitude: CLLocationDegrees = long ?? 0.0

         let regionDistance:CLLocationDistance = 1000
         let coordinates = CLLocationCoordinate2DMake(latitude, longitude)
        let regionSpan = MKCoordinateRegion(center: coordinates, latitudinalMeters: regionDistance, longitudinalMeters: regionDistance)
         let options = [
             MKLaunchOptionsMapCenterKey: NSValue(mkCoordinate: regionSpan.center),
             MKLaunchOptionsMapSpanKey: NSValue(mkCoordinateSpan: regionSpan.span)
         ]
         let placemark = MKPlacemark(coordinate: coordinates, addressDictionary: nil)
         let mapItem = MKMapItem(placemark: placemark)
        
        let subStrings = lblCustomerName.text?.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        mapItem.name = String(subStrings?[1] ?? "")
         mapItem.openInMaps(launchOptions: options)
     }
    
    func prevDayPressed()  {
        do {
            let day = try vm.currentDay.value()
            self.vm.currentDay.onNext(previousDay(date: day))
            self.vm.dateFormatter.dateFormat = "d EEEE"
            self.lblToday.text = vm.dateFormatter.string(from: try vm.currentDay.value())
            self.vm.dateFormatter.dateFormat = try vm.currentDay.value().dateFormatWithSuffix()
            lblDate.text = self.vm.dateFormatter.string(from: try vm.currentDay.value())
        } catch {
            print(error)
        }
        
    }
    
    func nextDayPressed()  {
        do {
            vm.currentDay.onNext(nextDay(date: try vm.currentDay.value()))
            vm.dateFormatter.dateFormat = "d EEEE"
            self.lblToday.text = vm.dateFormatter.string(from: try vm.currentDay.value())
            self.vm.dateFormatter.dateFormat = try vm.currentDay.value().dateFormatWithSuffix()
            lblDate.text = self.vm.dateFormatter.string(from: try vm.currentDay.value())
        } catch {
            print(error)
        }
    }
    
    
    
    func caculateBlocks(start : String , end: String) -> Int {
        
        let date1 = formatter.date(from: start)
        let date2 = formatter.date(from: end)
        
        let elapsedTime = date2!.timeIntervalSince(date1!)
        print("elapsedTime", elapsedTime)
        
        let halfhours = floor(elapsedTime / 60 / 30)
        
        return Int(halfhours)
    }
    
}

protocol OverlappingLayoutDelegate:AnyObject {
    func getitemSize(indexPath: IndexPath) ->CGSize
}

class CollectionViewOverlappingLayout: UICollectionViewFlowLayout {
   
    weak var delegate: OverlappingLayoutDelegate?
    
    var overlap: CGFloat = 30
    
    var sections: CGFloat = 1
    
    private var itemCount = 0
    
    private var cache = [UICollectionViewLayoutAttributes]()
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.scrollDirection = .horizontal
        self.minimumInteritemSpacing = 0
    }
    
    
    override func prepare() {
        super.prepare()
        cache = [UICollectionViewLayoutAttributes]()
//        if cache.isEmpty{
            guard let cv = collectionView else {
                return
            }
            
            itemCount = cv.numberOfItems(inSection: 0)
            
            let blockHeight : CGFloat = 75
            
            var prevXPositionEvent : CGFloat = 180.0
            
            for item in 0..<itemCount{
                let indexPath = IndexPath(item : item, section: 0)
                let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
                
                
                let xPosition : CGFloat = 0.00 + 37
                let yPosition = attributes.center.y + (blockHeight / 2)
                var xPositionEvent : CGFloat = 0.0 + 204
                var yPositionEvent : CGFloat = 0.0
                
                
                if attributes.indexPath.row == 0 {
                    // first time slot
                    attributes.zIndex = attributes.indexPath.row
                    
                    attributes.center = CGPoint(x: xPosition, y: yPosition)
                } else {
                    
                    if dayEventList[attributes.indexPath.row].isEmpty {
                        //  rest of the  time slots
                        attributes.center = CGPoint(x: xPosition, y: CGFloat(CGFloat(CGFloat(attributes.indexPath.row) * blockHeight) + (blockHeight / 2)))
                        
                    }else{
                        _ = 0
                        yPositionEvent = calculatePosotion(event: dayEventList[attributes.indexPath.row])
                        
                        if dayEventList[attributes.indexPath.row - 1].event?.startTimeString == dayEventList[attributes.indexPath.row].event?.startTimeString {
                            xPositionEvent = prevXPositionEvent + 256
                            
                            prevXPositionEvent  = xPositionEvent
                      
                        }else{
                            prevXPositionEvent = 204
                        }
                        attributes.zIndex = attributes.indexPath.row
                        //numberOfItems - attributes.indexPath.row //Other cells below the first one
                        
                        attributes.center = CGPoint(x: xPositionEvent, y: yPositionEvent)
                    }
                }
                attributes.size = delegate?.getitemSize(indexPath: indexPath) ?? CGSize.zero
                // end of calculation
                cache.append(attributes)
            }
//        }
    }
    
    
    
    override var collectionViewContentSize: CGSize {
        let xSize = conntentWidth
        let ySize = conntentHeigh

        var contentSize = CGSize(width: xSize, height: ySize)

        if self.collectionView!.bounds.size.width > contentSize.width {
            contentSize.width = self.collectionView!.bounds.size.width
        }

        if self.collectionView!.bounds.size.height > contentSize.height {
            contentSize.height = self.collectionView!.bounds.size.height
        }

        return contentSize
    }
    
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        
        return cache.filter{rect.intersects($0.frame)}
    }
    
    override func initialLayoutAttributesForAppearingItem(at itemIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? {

        for attributes in cache
            where attributes.indexPath == itemIndexPath{
             return attributes
        }
        
        return nil
    }
    
    
    func calculatePosotion(event : DailyEvent) -> CGFloat {
        let blockHeight : Int = 75
        let blocksCount = event.event?.caculateBlocks()
        let startTime = (dayEventList.first?.time)!
        let blockCountFromTop = caculateDiffrence(startTime: startTime, endTime: (event.event?.startTimeString ?? "")!)
        let posotions = blockCountFromTop * blockHeight + (blocksCount! * (blockHeight / 2))
        return CGFloat(posotions)
    }
    
    func caculateDiffrence(startTime : String, endTime : String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
    
        let date1 = formatter.date(from: startTime)!
        let date2 = formatter.date(from: endTime)!
        let elapsedTime = date2.timeIntervalSince(date1)
        let halfhours = floor(elapsedTime / 60 / 30)
//        print("halfhours", halfhours)
        return Int(halfhours)
    }
    
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        return UICollectionViewLayoutAttributes(forCellWith: indexPath)
    }
}



extension DailyEventsVC : UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, OverlappingLayoutDelegate {
    func getitemSize(indexPath: IndexPath) -> CGSize {
        let size = collectionView(self.dailyJobsCollection, layout: self.dailyJobsCollection.collectionViewLayout, sizeForItemAt: indexPath)
        return size
    }
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dayEventList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if(dayEventList[indexPath.row].isEmpty){
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DailyTimeCell", for: indexPath) as! DailyTimeCVC
            cell.layoutIfNeeded()
            var sameDay = false
            if(Calendar.current.isDate(self.today, equalTo: Date(), toGranularity: .day)){
                sameDay = true
            }
            cell.configreCell(time: dayEventList[indexPath.row].time, sameDay: sameDay, prevTime: indexPath.row != 0 ? dayEventList[indexPath.row - 1].time : nil )
            return cell
        }else{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DailyEventCell", for: indexPath) as! DailyEventCVC
            cell.configreCell(event: dayEventList[indexPath.row])
            cell.layoutIfNeeded()
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if(dayEventList[indexPath.row].isEmpty){
            return CGSize(width: 74, height: 75)
            
        }else{
            let blockCount = dayEventList[indexPath.row].event?.caculateBlocks() ?? 0
            if blockCount <= 0{
                return CGSize(width: 0, height: 0)
            }
            return CGSize(width: 250, height: CGFloat(blockCount * 75))
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
    
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
         return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        showJobPopup(indexPath: indexPath)
    }
    
}


extension DailyEventsVC {

    /// Create and configure from common calendar configuration (mode should be .daily when used from root).
    static func create(with config: EventsCalendarConfiguration) -> DailyEventsVC {
        let storyboard = UIStoryboard(name: "Jobs", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: String.DailyJobsVC) as! DailyEventsVC
        vc.configuration = config
        vc.today = config.date
        vc.vm.currentDay.onNext(config.date)
        if let onViewModeChange = config.onViewModeChange {
            vc.vm.weeklyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.weekly) } }).disposed(by: vc.bag)
            vc.vm.monthlyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.monthly) } }).disposed(by: vc.bag)
        }
        if let onDateChange = config.onDateChange {
            vc.vm.currentDay.subscribe(onNext: { onDateChange($0) }).disposed(by: vc.bag)
        }
        return vc
    }

    /// Events from configuration filtered to the given day (config may contain a whole month).
    private func eventsFromConfig(for date: Date) -> [CalendarEvent] {
        guard let config = configuration else { return [] }
        return config.events.filter { event in
            guard let d = event.bookingDate else { return false }
            return Calendar.current.isDate(d, inSameDayAs: date)
        }
    }

    /// Loads events from configuration for the current day and applies them. Events come only from config.
    private func loadFromConfiguration() {
        guard let config = configuration else { return }
        applyEvents(eventsFromConfig(for: config.date))
    }

    /// Applies a list of events to the daily view (time slots + event cells and reload).
    private func applyEvents(_ eventList: [CalendarEvent]) {
        vm.eventList = eventList
        dayEventList = vm.getBaseSlots(eventList: eventList)
        timeSlotsCount = dayEventList.count
        conntentHeigh = CGFloat(dayEventList.count * 75)
        for (index, event) in eventList.enumerated() {
            if index != 0 && eventList[index - 1].startTimeString == event.startTimeString { conntentWidth += 256 }
            dayEventList.append(DailyEvent(event: event, time: event.startTimeString, isEmpty: false))
        }
        dailyJobsCollection.reloadData()
    }

}


extension Date {

    func dateFormatWithSuffix() -> String {
        return "dd'\(self.daySuffix())' MMMM"
    }

    func daySuffix() -> String {
        let calendar = Calendar.current
        let components = (calendar as NSCalendar).components(.day, from: self)
        let dayOfMonth = components.day
        switch dayOfMonth {
        case 1, 21, 31:
            return "st"
        case 2, 22:
            return "nd"
        case 3, 23:
            return "rd"
        default:
            return "th"
        }
    }
}

