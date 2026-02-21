//
//  JobsTVCell.swift
//  MotorOne
//
//  Created by Lahiru Chathuranga on 12/12/19.
//  Copyright © 2019 ElegantMedia. All rights reserved.
//

import UIKit
import RxCocoa
import RxSwift

class JobsTVCell: UITableViewCell {
    
    // MARK: - Outlets
    @IBOutlet weak var jobIdAndCustomerNameLabel: UILabel!
    @IBOutlet weak var dateTimeLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var statusButton: UIButton!
    @IBOutlet weak var colorView: UIView!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var btnMap: UIButton!
    
    //
    let bag = DisposeBag()
    
    
    var yourobj : ((Int?) -> Void)? = nil
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        backView.roundCorners(corners: [.bottomRight, .topRight], radius: 6.0)
        colorView.roundCorners(corners: [.topLeft, .bottomLeft], radius: 6.0)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    func configureCell(with model: CalendarEvent) {
        
        // Set event info
        let name = "\(model.eventId ?? "") - \(model.title?.capitalized ?? "") \(model.subtitle?.capitalized ?? "")"
        jobIdAndCustomerNameLabel.text = name
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = "HH:mm"
        let time = dateFormatterGet.date(from: model.startTimeString ?? "00:00")
        dateFormatterGet.dateFormat = "h:mm a"
        dateTimeLabel.text = "\(model.bookingDateString ?? "") - \(dateFormatterGet.string(from: time ?? Date()))"
        
        addressLabel.text = model.location
        
        btnMap.tag = Int(model.eventId ?? "0") ?? 0
        
        if let latitude = model.latitude, let longitude = model.longitude{
            
            let longitudeDouble = Double(latitude)?.truncate(places: 2)
            let latitudeRounded = Double(longitude)?.truncate(places: 2)
            
            if latitudeRounded == 0.00 && longitudeDouble == 0.00{
                btnMap.isHidden = true
                btnMap.isUserInteractionEnabled = false
            }else{
                btnMap.isHidden = false
                btnMap.isUserInteractionEnabled = true
            }
           
        }
        
        // Set event status
        switch EventStatus(rawValue: model.status ?? "") {
        case .Inprogress:
            statusButton.setTitle("In Progress", for: .normal)
            statusButton.setTitleColor(.jobStatusInprogressColor, for: .normal)
            backView.backgroundColor = .white
            backView.addLayerEffects(with: .clear, borderWidth: 1.0, cornerRadius: 6.0)
            colorView.backgroundColor = .jobStatusInprogressColor
        case .Upcoming:
            statusButton.setTitle("Upcoming", for: .normal)
            statusButton.setTitleColor(.jobStatusUpcomingColor, for: .normal)
            backView.backgroundColor = .white
            backView.addLayerEffects(with: .clear, borderWidth: 1.0, cornerRadius: 6.0)
            colorView.backgroundColor = .jobStatusUpcomingColor
            
        case .Completed, .Invoiced:
            statusButton.setTitle("Completed", for: .normal)
            statusButton.setTitleColor(.jobStatusCompletedColor, for: .normal)
            backView.backgroundColor = .clear
            backView.addLayerEffects(with: UIColor(red:0.29, green:0.29, blue:0.29, alpha:0.2)
                , borderWidth: 1.0, cornerRadius: 6.0)
            colorView.backgroundColor = .jobStatusCompletedColor
            
        default:
            statusButton.setTitle("status", for: .normal)
            backView.backgroundColor = .white
            break
        }
        
    }
    
    @IBAction func openMapAction(_ sender: UIButton) {
        if let btnAction = self.yourobj
        {
            btnAction(btnMap.tag)
        }
    }
    
}
