//
//  WeeklyEventsVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-18.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa
import MapKit


fileprivate var weekEventList = [DailyEvent]()
fileprivate var conntentHeigh : CGFloat = 0
fileprivate var iso8601Callendar = Calendar(identifier: .iso8601)
fileprivate var cache = [UICollectionViewLayoutAttributes]()

class WeeklyEventsVC: BaseVC {
    
    let bag = DisposeBag()
    let vm = WeeklyEventsVM()
    
    @IBOutlet weak var btnDailyView: UIButton!
    @IBOutlet weak var btnWeeklyView: UIButton!
    @IBOutlet weak var btnMonthlyView: UIButton!

    @IBOutlet weak var btnPrevWeek: UIButton!
    @IBOutlet weak var btnNxtWeek: UIButton!
    
    @IBOutlet weak var stackDatesList: UIStackView!
    @IBOutlet weak var weeklyJobsCV: UICollectionView!{
        didSet{
            weeklyJobsCV.dataSource = self
            weeklyJobsCV.delegate = self
        }
    }
    @IBOutlet var lblDatesList: [UILabel]!
    
    @IBOutlet weak var topview: UIView!
    
    var today = Date()

    /// When set, events are loaded only from config (same as DailyEventsVC).
    var configuration: EventsCalendarConfiguration?

    @IBOutlet weak var jobPopupView: UIView!
    @IBOutlet weak var jobNameLabel: UILabel!
    @IBOutlet weak var dateTimeLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var mapBtn: UIButton!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var closeBtn: UIButton!
    @IBOutlet weak var jobDetailBtn: UIButton!
    
    var selectedLatitude = "0.0"
    var selectedLongitude = "0.0"
    
    var selectedJobIndex = 0
    var timeSlotsCount = 0
    
    let jobDateFormatter = DateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        
        addObservers()
        weekChanged()
    }
    
    fileprivate func setupUI() {
        jobPopupView.isHidden = true
//        let gradient: CAGradientLayer = CAGradientLayer()
//        gradient.colors = [UIColor(rgb: 0x0aadd9).withAlphaComponent(0.19).cgColor, UIColor(rgb: 0xc1d8f4).withAlphaComponent(0.19).cgColor]
//        gradient.locations = [0.0 , 1.0]
//        gradient.frame = CGRect(x: 0.0, y: 0.0, width: self.view.frame.size.width, height: self.view.frame.size.height)
//        self.view.layer.insertSublayer(gradient, at: 0)
        
        let layout = weeklyJobsCV.collectionViewLayout as! WeeklyCollectionViewOverlappingLayout
        layout.delegate = self
        
        
        topview.layer.cornerRadius = 20
        topview.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        self.setBackgroundImageForNavigationBar(with: UIImage(named: "bg_img_white_topnavbar")!)
        topview.addShadow()
        
    }
    
    
    func addObservers() {
        btnDailyView.rx.tap.subscribe() {[weak self] event in
            self?.vm.dailyViewSelected.accept(true)
        }.disposed(by: bag)
        
        
        btnWeeklyView.rx.tap.subscribe() {[weak self] event in
            
        }.disposed(by: bag)
        
        btnMonthlyView.rx.tap.subscribe() {[weak self] event in
            self?.vm.monthlyViewSelected.accept(true)
        }.disposed(by: bag)
        
        btnPrevWeek.rx.tap.subscribe(){ [weak self]  event in
            do{
                self?.today = Calendar.current.date(byAdding: .day, value: -7, to: try self!.vm.currentDay.value())!
                self?.vm.currentDay.onNext(self?.today ?? Date())
                self?.weekChanged()
            }catch{
                print(error)
            }
            
        }.disposed(by: bag)
        
        btnNxtWeek.rx.tap.subscribe(){ [weak self]  event in
            do{
                self?.today = Calendar.current.date(byAdding: .day, value: 7, to: try self!.vm.currentDay.value())!
                self?.vm.currentDay.onNext(self?.today ?? Date())
                self?.weekChanged()
            }catch{
                print(error)
            }
        }.disposed(by: bag)
        
        closeBtn.rx.tap.subscribe() {[weak self] event in
            self?.removeBluredView()
            self?.jobPopupView.isHidden = true
            self?.weeklyJobsCV.isUserInteractionEnabled = true
        }.disposed(by: bag)
        
        mapBtn.rx.tap.subscribe(){[weak self] event in
            self?.openMapForPlace()
        }.disposed(by: bag)
        
        jobDetailBtn.rx.tap.subscribe(){[weak self] event in
            self?.removeBluredView()
            self?.jobPopupView.isHidden = true
            self?.weeklyJobsCV.isUserInteractionEnabled = true
          
            
        }.disposed(by: bag)
        
    }
    
    func showJobPopup(indexPath :  IndexPath)  {
        selectedJobIndex = indexPath.row - timeSlotsCount
        jobPopupView.isHidden = false
        self.weeklyJobsCV.isUserInteractionEnabled = false
        let job = vm.getEventDetails(row: selectedJobIndex)
        if(job.0 != nil){
            addBluredView()
            self.view.addSubview(jobPopupView)
            self.jobPopupView.center = view.center
            
            let guide = view.safeAreaLayoutGuide
            jobPopupView!.translatesAutoresizingMaskIntoConstraints = false
            jobPopupView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: view.bounds.width/10).isActive = true
            jobPopupView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -(view.bounds.width/10)).isActive = true
            jobPopupView!.heightAnchor.constraint(equalTo: guide.heightAnchor, multiplier: 0.27).isActive = true
            jobPopupView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 0).isActive = true
            
            jobNameLabel.text = ("\(job.0 ?? "") - \(job.1 ?? "") \(job.2 ?? "")")
            
            var date = Date()
            
            jobDateFormatter.dateFormat = "MM/dd/yyyy"
            date = jobDateFormatter.date(from: job.3 ?? "\(Date())") ?? Date()
            jobDateFormatter.dateFormat = "dd/MM/yyyy"
            let jobDate = jobDateFormatter.string(from: date)
            
            jobDateFormatter.dateFormat = "HH:mm"
            date = jobDateFormatter.date(from: job.4 ?? "\(Date())")!
            jobDateFormatter.dateFormat = "hh:mm a"
            let startTime = jobDateFormatter.string(from: date)
            
            dateTimeLabel.text = "\(jobDate) - \(startTime)"
            addressLabel.text = job.5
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
            statusLabel.attributedText = statusAttrString
            break

        case .Upcoming:
            let statusString = "Upcoming"
            let color = UIColor.jobStatusUpcomingColor
            let statusAttribute = [ NSAttributedString.Key.foregroundColor: color ]
            let statusAttrString = NSAttributedString(string: statusString, attributes: statusAttribute)
            statusLabel.attributedText = statusAttrString
            break
            
        case .Completed, .Invoiced:
            let statusString = "Completed"
            let color = UIColor.jobStatusCompletedColor
            let statusAttribute = [ NSAttributedString.Key.foregroundColor: color ]
            let statusAttrString = NSAttributedString(string: statusString, attributes: statusAttribute)
            statusLabel.attributedText = statusAttrString
            break
            
        default:
            statusLabel.text = "status"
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
        
        let subStrings = jobNameLabel.text?.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        mapItem.name = String(subStrings?[1] ?? "")
         mapItem.openInMaps(launchOptions: options)
     }
    
    func weekChanged() {
        self.vm.dateFormatter.dateFormat = "yyyyMMdd"
        do {
            let week = iso8601Callendar.currentWeekBoundary(date: try vm.currentDay.value())
            let startDate = vm.dateFormatter.string(from: week?.startOfWeek ?? Date())
            let endDate = vm.dateFormatter.string(from: week?.endOfWeek ?? Date())
            loadFromConfiguration(startDate: startDate, endDate: endDate)
            updateDatesArray(startDate: week?.startOfWeek ?? Date(), endDate: week?.endOfWeek ?? Date(), today: Date())
        } catch {
            print(error)
        }
    }
    
    func updateDatesArray(startDate : Date, endDate : Date, today : Date) {

        var myRange = datesRange(from: startDate, to: endDate)
        print("myRange", myRange)
        myRange.removeLast()
        vm.dateFormatter.dateFormat = "d"
        for (index, date) in myRange.enumerated(){
            lblDatesList[index].text = "\(vm.dateFormatter.string(from: date))"
            
            print("today \(today) date\(date)")
            if(today == date){
                lblDatesList[index].textColor = UIColor.white
                lblDatesList[index].backgroundColor = #colorLiteral(red: 0, green: 0.7628872991, blue: 0.8249930739, alpha: 1)
                lblDatesList[index].layer.cornerRadius = 5
                lblDatesList[index].clipsToBounds = true
            }else{
                lblDatesList[index].textColor = UIColor.black
                lblDatesList[index].backgroundColor = UIColor.clear
            }
        }

    }
    
    func datesRange(from: Date, to: Date) -> [Date] {
        if from > to { return [Date]() }

        var tempDate = from
        var array = [tempDate]

        while tempDate < to {
            tempDate = Calendar.current.date(byAdding: .day, value: 1, to: tempDate)!
            array.append(tempDate)
        }

        return array
    }
    
}

protocol WeeklyOverlappingLayoutDelegate:class {
    func getitemSize(indexPath: IndexPath) ->CGSize
    func getToday() -> Date
}

class WeeklyCollectionViewOverlappingLayout: UICollectionViewFlowLayout {
   
    weak var delegate: WeeklyOverlappingLayoutDelegate?
    
    var overlap: CGFloat = 30
    
    var sections: CGFloat = 1
    
    private var itemCount = 0
    
   
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.scrollDirection = .horizontal
        self.minimumInteritemSpacing = 0
        
    }
    
    
    override func prepare() {
        super.prepare()
        if cache.isEmpty{
            guard let cv = collectionView else {
                return
            }
            
            itemCount = cv.numberOfItems(inSection: 0)
            
            let blockHeight : CGFloat = 50
            
            var prevXPositionEvent : CGFloat = 0 + (((delegate?.getitemSize(indexPath: IndexPath(row: 0, section: 0)).width)!) / 2)
            
            for item in 0..<itemCount{
                let indexPath = IndexPath(item : item, section: 0)
                let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
                
                
                let xPosition : CGFloat = UIScreen.main.bounds.width/2
//                    0.00 + 21.5
                let yPosition = attributes.center.y + 25
                var xPositionEvent : CGFloat = 0.0
                var yPositionEvent : CGFloat = 0.0
                
                
                if attributes.indexPath.row == 0 {
                    // first time slot
                    attributes.zIndex = attributes.indexPath.row
                    
                    attributes.center = CGPoint(x: xPosition, y: yPosition)
                } else {
                    
                    if weekEventList[attributes.indexPath.row].isEmpty {
                        //  rest of the  time slots
                        attributes.center = CGPoint(x: xPosition, y: CGFloat(CGFloat(CGFloat(attributes.indexPath.row) * blockHeight) + (blockHeight / 2)))
                        
                    }else{
                        _ = 0
                        yPositionEvent = calculateYPosotion(event: weekEventList[attributes.indexPath.row])
                        xPositionEvent = calculateXPosotion(event: weekEventList[attributes.indexPath.row], width: (delegate?.getitemSize(indexPath: indexPath).width)!)
                        attributes.zIndex = attributes.indexPath.row
                        //numberOfItems - attributes.indexPath.row //Other cells below the first one
                        
                        attributes.center = CGPoint(x: xPositionEvent, y: yPositionEvent)
                    }
                }
                
                attributes.size = delegate?.getitemSize(indexPath: indexPath) ?? CGSize.zero
                print("attributes.size", attributes.size)
                // end of calculation
                cache.append(attributes)
            }
        }
    }
    
    
    
    override var collectionViewContentSize: CGSize {
        let xSize = self.collectionView!.bounds.size.width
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
    
    
    func calculateYPosotion(event : DailyEvent) -> CGFloat {
        let blocksCount = event.event?.caculateBlocks()
        let startTime = (weekEventList.first?.time)!
        let blockCountFromTop = caculateDiffrence(startTime: startTime, endTime: (event.event?.startTimeString ?? "")!)
        let posotions = blockCountFromTop * 50 + (blocksCount! * 25) + 6
        /// 6 is padding top
        return CGFloat(posotions)
    }
    
    func calculateXPosotion(event : DailyEvent, width : CGFloat) -> CGFloat {
        let week = iso8601Callendar.currentWeekBoundary(date: delegate?.getToday() ?? Date())
        let components = iso8601Callendar.dateComponents([.day], from: week?.startOfWeek ?? Date(), to: event.event?.formatetdDate() ?? Date())

        print("days",components.day)

        let posotions = (CGFloat(components.day!) * width) + (width / 2) + 43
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




extension WeeklyEventsVC : UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, WeeklyOverlappingLayoutDelegate {
    func getToday() -> Date {
        return self.today
    }
    
    
    func getitemSize(indexPath: IndexPath) -> CGSize {
        let size = collectionView(self.weeklyJobsCV, layout: self.weeklyJobsCV.collectionViewLayout, sizeForItemAt: indexPath)
        return size
    }


    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return weekEventList.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let identifier = "weeklyJobCell"
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath) as? WeeklyEventsCVC else {
            fatalError("Failed to dequeue WeeklyEventsCVC with identifier \(identifier). Ensure it is registered in Interface Builder or via register(_:forCellWithReuseIdentifier:).")
        }
        cell.configureCell(model: weekEventList[indexPath.row])
        return cell
        
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if(weekEventList.count > 0){
        if(weekEventList[indexPath.row].isEmpty){
            return CGSize(width: self.view.bounds.width, height: 50)

        }else{
            let blockCount = weekEventList[indexPath.row].event?.caculateBlocks() ?? 0
            if blockCount <= 0{
                return CGSize(width: 0, height: 0)
            }
            return CGSize(width: (self.view.bounds.width - 86) / 7, height: CGFloat(blockCount * 50))
        }}else{
            
                return CGSize(width: 1, height: 1)
        }

    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {

        return 0
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
         return 0
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if !weekEventList[indexPath.row].isEmpty{
            showJobPopup(indexPath: indexPath)
        }
        
    }

}

extension WeeklyEventsVC {

    /// Create and configure from common calendar configuration (mode must be .weekly when used from root).
    static func create(with config: EventsCalendarConfiguration) -> WeeklyEventsVC {
        let storyboard = UIStoryboard(name: "Jobs", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: String.WeaklyJobsVC) as! WeeklyEventsVC
        vc.configuration = config
        vc.vm.currentDay.onNext(config.date)
        vc.today = config.date
        if let onViewModeChange = config.onViewModeChange {
            vc.vm.dailyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.daily) } }).disposed(by: vc.bag)
            vc.vm.monthlyViewSelected.subscribe(onNext: { state in if state { onViewModeChange(.monthly) } }).disposed(by: vc.bag)
        }
        if let onDateChange = config.onDateChange {
            vc.vm.currentDay.subscribe(onNext: { onDateChange($0) }).disposed(by: vc.bag)
        }
        return vc
    }

    /// Loads events from configuration for the given week range (startDate/endDate in "yyyyMMdd").
    private func loadFromConfiguration(startDate: String, endDate: String) {
        let eventList: [CalendarEvent]
        if let config = configuration {
            vm.dateFormatter.dateFormat = "yyyyMMdd"
            guard let weekStart = vm.dateFormatter.date(from: startDate),
                  let weekEnd = vm.dateFormatter.date(from: endDate) else {
                applyEvents([])
                return
            }
            eventList = config.events.filter { event in
                guard let d = event.bookingDate else { return false }
                return d >= weekStart && d <= weekEnd
            }
        } else {
            eventList = []
        }
        applyEvents(eventList)
    }

    /// Applies a list of events to the weekly view (slots + cells and reload).
    private func applyEvents(_ eventList: [CalendarEvent]) {
        vm.eventList = eventList
        weekEventList = vm.getBaseSlots(eventList: eventList)
        timeSlotsCount = weekEventList.count
        conntentHeigh = CGFloat(weekEventList.count * 75)
        for event in eventList {
            weekEventList.append(DailyEvent(event: event, time: event.startTimeString, isEmpty: false))
        }
        cache.removeAll()
        weeklyJobsCV.collectionViewLayout.invalidateLayout()
        weeklyJobsCV.reloadData()
    }
}

