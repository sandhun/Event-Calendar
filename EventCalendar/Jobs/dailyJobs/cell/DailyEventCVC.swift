//
//  DailyEventCVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-16.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit

class DailyEventCVC: UICollectionViewCell {
    @IBOutlet weak var lblTimeAndUsername: UILabel!
    @IBOutlet weak var lblAddressLine: UILabel!
    @IBOutlet weak var lblTime: UILabel!
    @IBOutlet weak var lblStatus: UILabel!
    @IBOutlet weak var colorDotView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func configreCell(event : DailyEvent?) {
        lblTimeAndUsername.text = ""
//        self.layer.borderWidth = 0
//        120,132,150,0.21
        
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOpacity = 0.10 
        self.layer.shadowOffset = CGSize(width: 0, height: 1)
        self.layer.shadowRadius = 10
        self.layer.masksToBounds = false
        
    
        
        if let event = event{
            lblTimeAndUsername.text = "\(event.event?.eventId ?? "") \(event.event?.title ?? "") - \(event.event?.subtitle ?? "")"
            lblAddressLine.text = event.event?.location
            
            lblTime.text = "\(event.event?.startTimeString ?? "") - \(event.event?.endTimeString ?? "")"
            
            lblStatus.text = event.event?.status
            
            switch EventStatus(rawValue: event.event?.status ?? "") {
            case .Inprogress:
                lblStatus.textColor = .jobStatusInprogressColor
                colorDotView.backgroundColor = .jobStatusInprogressColor
            case .Upcoming:
                lblStatus.textColor = .jobStatusUpcomingColor
                colorDotView.backgroundColor = .jobStatusUpcomingColor
            case .Completed, .Invoiced:
                lblStatus.textColor = .jobStatusCompletedColor
                colorDotView.backgroundColor = .jobStatusCompletedColor
                
            default:
                
                break
            }

            
        }
        
    }

}
