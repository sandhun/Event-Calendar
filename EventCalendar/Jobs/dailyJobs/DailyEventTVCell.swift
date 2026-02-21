//
//  DailyJobTableViewCell.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 9/23/20.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit

class DailyEventTVCell: UITableViewCell {

    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var lblJobId: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backView.roundCorners(corners: .allCorners, radius: 10)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
   }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func configureCell(with model: DailyEvent) {
        let subview = self.subviews
        subview.forEach { (view) in
            if(view.tag == 21){
                view.removeFromSuperview()
            }
        }
        if(!model.isEmpty){
            for index in 0...model.event!.caculateBlocks(){
                let lable = UILabel(frame : CGRect(x: 24, y: index * 50, width: 100, height: 20))
                lable.tag = 21
                 let formatter = DateFormatter()
                 formatter.dateFormat = "h:mm"
                
                var newTime = formatter.date(from: (model.event!.startTimeString ?? "00:00"))
                newTime?.addTimeInterval(TimeInterval(1800 * index))
                lable.text = formatter.string(from: newTime!)
                self.addSubview(lable)
            }
            self.lblJobId.isHidden = false
            self.lblJobId.text = model.event?.eventId
             self.backView.backgroundColor = .green
        }else if(model.isEmpty){
            let lable = UILabel(frame : CGRect(x: 24, y: 0, width: 100, height: 20))
            lable.text = model.time
            lable.tag = 21
            self.lblJobId.isHidden = true
            self.addSubview(lable)
            self.backView.backgroundColor = .clear
        }
    }
}
