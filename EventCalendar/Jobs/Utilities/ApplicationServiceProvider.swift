//
//  ApplicationService.swift
//  Copyright © 2019 ElegantMedia. All rights reserved.
//

import Foundation
import RealmSwift
import UIKit


enum Storyboard: String {
    case Auth
    case Main
    case SideMenu
    case TabBar
    case Jobs
    case CreateJob
    case Quotes
}

class ApplicationServiceProvider {
    
    static let shared = ApplicationServiceProvider()
    
    let bundleId = Bundle.main.bundleIdentifier ?? ""
    let deviceId = UIDevice.current.identifierForVendor!.uuidString
    let appDelegate: AppDelegate = UIApplication.shared.delegate as! AppDelegate
    let deviceType = "APPLE"
    
    let googleApiKey = "AIzaSyCwC1HKmH_7jKVEG-VcyvGYnE9eUH6Nt3A"
    
    let realmSchemaVersion: UInt64 = 0 // MARK: Update this if any Realm property changed happened
    
    private init() {}
    
    func configure() {
        
        //MARK: Logger
//        configureLogger()
        
        //MARK: Manage app UI
        manageUIAppearance()
        
        //MARK: Realm Step 1
        self.manageRealmMigration()
        
        //MARK: Realm Step 2
        self.printRealmPath()
    }
    
    // Setup application appearance
    private func manageUIAppearance() {
        // Set navigation bar tint / background color
        UINavigationBar.appearance().isTranslucent = false
        
        // Set navigation bar item / back button tint color
        UIBarButtonItem.appearance().tintColor = .lightGray
        
        // Set navigation title color to white
        UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        
        // Set back button image
        let backImage = UIImage(named: "ic_topnav_back")
        UINavigationBar.appearance().backIndicatorImage = backImage
        UINavigationBar.appearance().backIndicatorTransitionMaskImage = backImage
        
        // To remove the 1px seperator at the bottom of navigation bar
        UINavigationBar.appearance().setBackgroundImage(UIImage(), for: .any, barMetrics: .default)
        UINavigationBar.appearance().shadowImage = UIImage()
    }
    
    // Logger
//    private func configureLogger() {
//        let console = ConsoleDestination() // log to Xcode Console
//        log.addDestination(console)
//    }
    
    //MARK: Realm Migration
    func manageRealmMigration() {
        let config = Realm.Configuration(
            schemaVersion: realmSchemaVersion,
            migrationBlock: { migration, oldSchemaVersion in
                if (oldSchemaVersion < self.realmSchemaVersion) {
                    // Nothing to do!
                    // Realm will automatically detect new properties and removed properties
                    // And will update the schema on disk automatically
                }
        })
        Realm.Configuration.defaultConfiguration = config
        _ = try! Realm()
    }
    
    // Print Realm path
    private func printRealmPath() {
        print("Realm path: \(String(describing: try! Realm().configuration.fileURL))")
    }
    
    // Manage User Direction
    public func manageUserDirection(from vc: UIViewController? = nil, window: UIWindow? = nil) {

   
    }
    
    // Direct to Main Root window
    public func directToPath(in sb: Storyboard, for identifier: String, from vc: UIViewController? = nil, window: UIWindow? = nil) {
        let storyboard = UIStoryboard(name: sb.rawValue, bundle: nil)
        let topController = storyboard.instantiateViewController(withIdentifier: identifier)
        
//        appDelegate.setAsRoot(_controller: topController)
    }
    
    // Navigation push view Controller
    public func pushToViewController(in sb: Storyboard, for identifier: String, from vc: UIViewController?, data: Any? = nil) {
        
        let storyboard = UIStoryboard(name: sb.rawValue, bundle: nil)
        let destVc = storyboard.instantiateViewController(withIdentifier: identifier)
//        
//        if destVc is AppDetailsVC && data != nil {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! AppDetailsVC
//            if let _data = data as? AppDetail {
//                _vc.vm.type = _data
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }
//        else if destVc is AddCommentVC && data != nil {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! AddCommentVC
//            if let _data = data as? (InspectionType , [String: Any]) {
//                _vc.vm.inspectionType = _data.0
//                _vc.vm.jobID = _data.1["jobID"] as? String
//                
//                if let photo = _data.1["photo"] as? PhotoUpload{
//                _vc.vm.photo =  photo
//                }
//                if let edit = _data.1["edit"] as? Bool{
//                    _vc.editingPhoto =  edit
//                }
//                
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is JobInfoVC {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! JobInfoVC
//            if let _data = data as? JobSuccess {
//                _vc.vm.jobID = _data.jobid
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is PreInspectionCommentVC {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! PreInspectionCommentVC
//            if let _data = data as? (PhotoUploaded, [String: String]) {
//                _vc.vm.photo.accept(_data.0)
//                _vc.vm.photoType = PhotoType(rawValue: _data.0.imageCategory ?? "")
//                _vc.vm.jobStatusString = _data.1["status"]
//                _vc.vm.jobID = _data.1["jobID"]
//                if let imageID = _data.1["imageID"]{
//                _vc.vm.imageID = imageID
//                }
//
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is EmailReceiptVC {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! EmailReceiptVC
//            if let _data = data as? (String, String) {
//                _vc.vm.jobId.accept(_data.0)
//                _vc.vm.customerEmail1.accept(_data.1)
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is EditJobVC {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! EditJobVC
//            if let _data = data as? JobInfo{
//                _vc.vm.job = _data
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is QuoteInfoVC{
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! QuoteInfoVC
//            if let data = data as? Quote{
//                _vc.vm.quote = data
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//        }else if destVc is EditQuoteVC{
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! EditQuoteVC
//            if let data = data as? CreateQuote{
//                if data.jobid == 0{
//                    _vc.title = "Create Quote"
//                    _vc.isCreateAdditionalQuote = true
//                }
//                _vc.vm.jobQuote = data
//                
//            }
//            vc?.navigationController?.pushViewController(_vc, animated: true)
//            
//        }else if destVc is QuotesVC{
//            if vc is CreateQuoteVC || vc is EditQuoteVC{
//                let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! QuotesVC
//                _vc.isRedirectedFromCreateQuote = true
//                vc?.navigationController?.pushViewController(_vc, animated: true)
//                
//            }else{
//                vc?.navigationController?.pushViewController(destVc, animated: true)
//            }
//            
//        }else{
//            vc?.navigationController?.pushViewController(destVc, animated: true)
//        }
    }
    
    // Present view Controller
    public func presentViewController(in sb: Storyboard, for identifier: String, from vc: UIViewController?, style: UIModalPresentationStyle = .overCurrentContext, data: Any? = nil) {
        
        let storyboard = UIStoryboard(name: sb.rawValue, bundle: nil)
        let destVc = storyboard.instantiateViewController(withIdentifier: identifier)
        
        destVc.modalPresentationStyle = style
//        
//        if destVc is AppDetailsVC && data != nil {
//            let _vc = storyboard.instantiateViewController(withIdentifier: identifier) as! AppDetailsVC
//            if let _data = data as? AppDetail {
//                _vc.vm.type = _data
//            }
//            vc?.present(_vc, animated: true, completion: nil)
//        }
//        else {
//            vc?.present(destVc, animated: true, completion: nil)
//        }
    }
    
    // Get View Controller
    public func viewController(in sb: Storyboard, identifier: String) -> UIViewController {
        let storyboard = UIStoryboard(name: sb.rawValue, bundle: nil)
        let targetVC = storyboard.instantiateViewController(withIdentifier: identifier)
        return targetVC
    }
    
}

extension ApplicationServiceProvider {
    
    //MARK: Get url query from array of items (Int, String, Double etc. arrays)
    public func getQueryFromArray(key: String, array: [Any]) -> String? {
        
        var query = ""
        
        guard !(array.isEmpty) else {
            return nil
        }
        
        for i in 0...(array.count - 1) {
            query.append("\(key)[\(i)]=\(array[i])&")
        }
        
        query.removeLast()
        
        return query
        
    }
    
    
    //MARK: Get url query from dictionary
    public func getQueryFromDictionary(dict: [String: Any]) -> String? {
        
        var query = ""
        
        guard !(dict.isEmpty) else {
            return nil
        }
        
        for (key, value) in dict {
            query.append("\(key)=\(value)&")
        }
        
        query.removeLast()
        return query
        
    }
}
