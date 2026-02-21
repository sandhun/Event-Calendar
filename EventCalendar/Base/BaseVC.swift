//
//  BaseVC.swift
//  Copyright © 2019 ElegantMedia. All rights reserved.
//

import UIKit
import WebKit

class BaseVC: UIViewController, UIScrollViewDelegate, UITextFieldDelegate, UITextViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    let baseVM = BaseVM()
    
    let imagePicker = UIImagePickerController()
    
    var button1 : UIBarButtonItem!
    
    var blureView : UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        imagePicker.delegate = self
        baseVM.setDateFormat(format: "dd/MM/yyyy")
        
    }
    
    // Hide the keyboard when tap background
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    // Back navigation
    func goBack() {
        navigationController?.popViewController(animated: true)
    }
    
    // Dismiss Top VC
    func dismissTop() {
        dismiss(animated: true, completion: nil)
    }
    
    

    
    func changeMenuButtonColor(color : UIColor) {
        if(button1 != nil){
            button1.tintColor = color}
    }
    
    // Apply gradient to Navigation bar
    func addingGradientToNavBar(gradientColors: [UIColor], horizontally: Bool) {
        let bgimage = self.imageWithGradient(startColor: gradientColors.first ?? .clear, endColor: gradientColors.last ?? .clear, size: CGSize(width: UIScreen.main.bounds.size.width, height: self.getFullNavBarHeight()), horizontally: horizontally)
        navigationController?.navigationBar.barTintColor = UIColor(patternImage: bgimage!)
    }
    
    func imageWithGradient(startColor: UIColor, endColor: UIColor, size: CGSize, horizontally: Bool = true) -> UIImage? {
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        gradientLayer.colors = [startColor.cgColor, endColor.cgColor]
        
        if horizontally {
            gradientLayer.startPoint = CGPoint(x: 0.0, y: 1.0)
            gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        } else {
            gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
            gradientLayer.endPoint = CGPoint(x: 0.0, y: 1.0)
        }
        
        UIGraphicsBeginImageContext(gradientLayer.bounds.size)
        gradientLayer.render(in: UIGraphicsGetCurrentContext()!)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
    
    
    func openUrl(url : String) {
        if let url = URL(string: url) {
            UIApplication.shared.open(url)
        }
    }
    
    func addBluredView() {
        blureView = UIView()
        blureView.frame = self.view.frame
        blureView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        blureView.isUserInteractionEnabled = false
        view.addSubview(blureView)
    }
    
    func removeBluredView() {
        blureView.removeFromSuperview()
    }
    
    func getFullNavBarHeight() -> CGFloat {
        if UIDevice.current.hasNotch {
            return (64 + 52 + 24)
        } else {
            return (64 + 52)
        }
    }
    
    func setBackgroundImageForNavigationBar(with image: UIImage) {
        navigationController?.setBackgroundImage(image)

        navigationController?.navigationBar.backItem?.rightBarButtonItem?.tintColor = .white
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
    }

    
    func setDelegatesForTextEditors(tfs: [UITextField] = [], tvs: [UITextView] = []) {
        tfs.forEach({ tf in
            tf.delegate = self
        })
        
        tvs.forEach({ tv in
            tv.delegate = self
        })
    }
    
    
    // Load Url in webview
    func loadUrlInWebView(urlString: String, webView: WKWebView) {
        if let url = URL(string: urlString) {
            var urlRequest = URLRequest(url: url)
            urlRequest.cachePolicy = .returnCacheDataElseLoad
            webView.load(urlRequest)
            webView.allowsBackForwardNavigationGestures = true
        }
    }
    
    // Load html string in webview
    func loadHtmlStringInWebView(htmlString: String, webView: WKWebView) -> Void {
        webView.loadHTMLString(htmlString, baseURL: nil)
    }
    
    // Set TableView contet offset to zero
    func setTableViewContentOffset(_ tableView: UITableView, listCount: Int, animated: Bool = true) {
        
        guard listCount > 0 else {
            return
        }
        
        tableView.layoutIfNeeded()
        tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: animated)
        tableView.setContentOffset(.zero, animated: false)
    }
    
}
