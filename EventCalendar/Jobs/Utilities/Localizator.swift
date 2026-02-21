//
//  Localizator.swift
//  Copyright © 2019 Elegant Media Pvt Ltd. All rights reserved.
//

import Foundation
import UIKit

public class Localizator {
    fileprivate func NSLocalizedString(_ key: String) -> String {
        return Foundation.NSLocalizedString(key, comment: "")
    }
}

extension String {
    // Storyboard identifiers
    
    // ViewControllers - Calendar Events
    static let DailyJobsVC = NSLocalizedString("DailyJobsVC", comment: "")
    static let MonthlyJobsVC = NSLocalizedString("MonthlyJobsVC", comment: "")
    static let WeaklyJobsVC = NSLocalizedString("WeaklyJobsVC", comment: "")
    static let JobsCalendarRootVC = NSLocalizedString("JobsCalendarRootVC", comment: "")
}
