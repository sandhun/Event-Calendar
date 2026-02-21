//
//  BaseVM.swift
//  Copyright © 2019 ElegantMedia. All rights reserved.
//

import Foundation
import SwiftyJSON
import Alamofire
import AlamofireImage
import UIKit


class BaseVM: NSObject {
    
    let dateFormatter = DateFormatter()
    
    func jsonToDictionary(from text: String) -> [String: Any]? {
             guard let data = text.data(using: .utf8) else { return nil }
             let anyResult = try? JSONSerialization.jsonObject(with: data, options: [])
             return anyResult as? [String: Any]
    }

    
    
}


extension BaseVM {
    
    func setDateFormat(format : String) {
        dateFormatter.dateFormat = format
    }

}
