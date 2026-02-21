//
//  DailyTimeCVC.swift
//  MotorOne
//
//  Created by Sandhun Senavirathna on 2020-12-16.
//  Copyright © 2020 ElegantMedia. All rights reserved.
//

import UIKit

class DailyTimeCVC: UICollectionViewCell {
    @IBOutlet weak var lblTime: UILabel!
    
    var border : UIView!
    @IBOutlet weak var currentTimeDot: UIView!
    
    @IBOutlet weak var dashedView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        border = UIView()
    }
    
    func configreCell(time : String?, sameDay : Bool = false, prevTime :  String? ){
//        self.layer.shadowColor = UIColor.black.cgColor
//        self.layer.shadowOpacity = 0.05
//        self.layer.shadowRadius = 0.5
//        self.layer.shadowOffset = CGSize(width: 1, height: 0)
//        self.layer.masksToBounds = false
        
//           border = UIView()
//           border.backgroundColor = UIColor(rgb: 0xb0bed4)
//           border.autoresizingMask = [.flexibleHeight, .flexibleLeftMargin]
//           border.frame = CGRect(x: frame.size.width - 1, y: 0, width: 1, height: frame.size.height)
//           border.alpha = 0.2
//           addSubview(border)
        
        currentTimeDot.layer.borderWidth = 2
        currentTimeDot.layer.borderColor = UIColor.white.cgColor
        currentTimeDot.isHidden = true
        
        if let time = time{
            
            lblTime.text = time
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "HH:mm"
            let jobtime = dateFormatter.date(from: time) ?? Date()
            let prevtime = dateFormatter.date(from: prevTime ??  time) ?? Date()
            
            
            let currentDate = Date()
            let currentTime = dateFormatter.string(from: currentDate)
           
            if(sameDay){
                
                if(jobtime < dateFormatter.date(from: currentTime) ?? Date()){
                    drawDottedLine(start: CGPoint(x: dashedView.bounds.midX, y: dashedView.bounds.minY), end: CGPoint(x: dashedView.bounds.midX, y: dashedView.bounds.maxY), view: dashedView)
                }else{
                    dashedView.removeLayer(layerName: "dash")
                }
                if(dateFormatter.date(from: currentTime) ?? Date() < jobtime && dateFormatter.date(from: currentTime) ?? Date() > prevtime){
                    print("dot add")
                    currentTimeDot.isHidden = false
                }
            }else{
                dashedView.removeLayer(layerName: "dash")
            }
            
        }
        
       
    }
    
    func drawDottedLine(start p0: CGPoint, end p1: CGPoint, view: UIView) {
        let shapeLayer = CAShapeLayer()
        shapeLayer.strokeColor = #colorLiteral(red: 0, green: 0.7628872991, blue: 0.8249930739, alpha: 1).cgColor
        shapeLayer.lineWidth = 1
        shapeLayer.lineDashPattern = [7, 5] // 7 is the length of dash, 5 is length of the gap.
        shapeLayer.name = "dash"
        let path = CGMutablePath()
        path.addLines(between: [p0, p1])
        shapeLayer.path = path
        view.layer.addSublayer(shapeLayer)
    }

}

extension UIView {
    func removeLayer(layerName: String) {
            for item in self.layer.sublayers ?? [] where item.name == layerName {
                    item.removeFromSuperlayer()
            }
        }
}
