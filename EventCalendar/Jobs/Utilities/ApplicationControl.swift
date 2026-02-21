//
//  ApplicationControl.swift
//  MotorOne
//
//  Created by Dushan Saputhanthri on 23/9/19.
//  Copyright © 2019 ElegantMedia. All rights reserved.
//

import Foundation
import UIKit

struct ApplicationControl {
    
    // Check with app scope and update values below
    static let appLoginType: LoginType = .Email_Password
    static let appMainInterfaceType: MainInterfaceType = .Main
    static let appNavigationInterfaceType: MainInterfaceType = .SideMenuNavigations
    static let appResetPassswordType: ResetPassswordType = .Email
    static let appChangePassswordType: ChangePassswordType = .CurrentPassword_NewPassword
    
}

public enum LoginType {
    case Email_Password
    case Username_Password
    case Mobile_Password
    case Mobile_OTP
}

public enum ResetPassswordType {
    case Email
    case Username
    case Mobile
}

public enum ChangePassswordType {
    case CurrentPassword_NewPassword
    case Token_NewPassword
}

public enum MainInterfaceType {
    case Main
    case SideMenuNavigations
    case TabBarNavigations
    case Custom
}
