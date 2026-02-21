//
//  WeeklyEventsCVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-18.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit

class WeeklyEventsCVC: UICollectionViewCell {
    
    @IBOutlet weak var lblTime: UILabel!
    @IBOutlet weak var backGroundView: UIView!
    @IBOutlet weak var separator: UIView!
    
    func configureCell(model : DailyEvent)  {
        
        if model.isEmpty{
            lblTime.text = model.time
            self.backGroundView.backgroundColor = .clear
            self.backGroundView.cornerRadius = 0
            separator.isHidden = false
        }else{
            lblTime.text = ""
            separator.isHidden = true
            self.backGroundView.cornerRadius = 5
            switch EventStatus(rawValue: model.event?.status ?? "") {
            case .Inprogress:
                self.backGroundView.backgroundColor = .jobStatusInprogressColor
            case .Upcoming:
                
                self.backGroundView.backgroundColor = .jobStatusUpcomingColor
                
            case .Completed, .Invoiced:
              
                self.backGroundView.backgroundColor = .jobStatusCompletedColor
                
            default:
                self.backGroundView.backgroundColor = .white
                break
            }
//            self.backGroundView.addShadow()
        }
    }
    
}
