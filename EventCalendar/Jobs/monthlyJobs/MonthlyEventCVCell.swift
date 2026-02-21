//
//  MonthlyEventCVCell.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/28/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa

protocol MonthlyProtocol {
    func goToDailyCalendar(_ model: MontlyJobsPerDay)
}

class MonthlyEventCVCell: UICollectionViewCell {
    
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var eventView: UIView!
    @IBOutlet weak var lblDate: UILabel!
    var job:MontlyJobsPerDay?
    
    var monthlyCellProtocol: MonthlyProtocol?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    
    func configureCell(with model: MontlyJobsPerDay) {
        job = model
        bgView.layer.borderColor = UIColor(red:0.69, green:0.75, blue:0.83, alpha:0.3).cgColor
        bgView.layer.borderWidth = 1
        eventView.layer.cornerRadius = 5
        
        lblDate.textColor = UIColor.init(rgb: 0x4A4A4A)
        
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        
        lblDate.text = formatter.string(from: model.date)
        
        
        eventView.subviews.forEach({
            if($0.tag == 21){
                $0.removeFromSuperview()
            }
        })
        print("date \(model.date) isthismonth \(model.isThisMonth)")
        if(model.isThisMonth){
            if(model.events != nil){
                eventView.backgroundColor = .white
                eventView.addSubview(createEventContentView(model: model))
                bgView.addShadow()
            }else{
                eventView.backgroundColor = .clear
            }
        }else{
            eventView.backgroundColor = .clear
            lblDate.textColor = UIColor.init(rgb: 0x4A4A4A).withAlphaComponent(0.36)
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        contentView.isUserInteractionEnabled = true
        contentView.addGestureRecognizer(tap)
        
    }
    
    @objc func handleTap(_ sender: UITapGestureRecognizer? = nil) {
        monthlyCellProtocol?.goToDailyCalendar(job ?? MontlyJobsPerDay(date: Date()))
    }
    
    func createEventContentView(model : MontlyJobsPerDay) -> UIView {
        
        let jobViewHeight : CGFloat = 14
        
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 24, width: eventView.frame.width, height: eventView.frame.height - 24))
       
        for (index, event) in model.events!.enumerated(){
            let dot = UIView(frame: CGRect(x: 5, y: (jobViewHeight / 2) - 3.5, width: 7, height: 7))
            dot.backgroundColor = UIColor(red:0.01, green:0.71, blue:0.79, alpha:1)
            dot.layer.cornerRadius = 3.5
            dot.tag = 21
            let label = UILabel(frame: CGRect(x: 15, y: 0, width: eventView.frame.width - 15, height: jobViewHeight))
            label.text = event.eventId
            label.textColor = UIColor.init(rgb: 0x4A4A4A)
            label.font = UIFont(name:"OpenSans-Bold", size:8)
            label.tag = 2
            
            let singleJobView = UIView(frame: CGRect(x: 0, y: CGFloat(jobViewHeight * CGFloat(index)), width: eventView.frame.width, height: jobViewHeight))
            
            singleJobView.addSubview(dot)
            singleJobView.addSubview(label)
            
            singleJobView.tag = 21
            
            scrollView.addSubview(singleJobView)
            
            NSLayoutConstraint(item: singleJobView, attribute: .leading, relatedBy: .equal, toItem: scrollView, attribute: .leadingMargin, multiplier: 1, constant: 10).isActive = true
            NSLayoutConstraint(item: singleJobView, attribute: .width, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: eventView.frame.width).isActive = true
            NSLayoutConstraint(item: singleJobView, attribute: .top, relatedBy: .equal, toItem: scrollView, attribute: .topMargin, multiplier: 1, constant: CGFloat(jobViewHeight * CGFloat(index))).isActive = true
            NSLayoutConstraint(item: singleJobView, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: jobViewHeight).isActive = true
            
            
        }
        scrollView.contentSize = CGSize(width: eventView.frame.width, height:CGFloat(model.events!.count) * jobViewHeight)
        scrollView.tag = 21
        return scrollView
        
        
    }
    
}
