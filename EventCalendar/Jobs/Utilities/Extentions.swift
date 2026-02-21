//
//  Extentions.swift
//  Copyright © 2019 ElegantMedia Pvt Ltd. All rights reserved.
//

import Foundation
import UIKit

extension UIView {
    func addLayerEffects(with borderColor: UIColor? = nil, borderWidth: CGFloat = 0.0, cornerRadius: CGFloat = 0.0) {
        self.layer.borderColor = borderColor?.cgColor
        self.layer.borderWidth = borderWidth
        self.layer.cornerRadius = cornerRadius
        self.clipsToBounds = true
    }
    
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }
    
    func addShadow(offSet: CGFloat = 2.0, color: UIColor = .lightGray) {
        self.layer.shadowColor = color.cgColor
        self.layer.shadowOffset = CGSize(width: offSet, height: offSet)
        self.layer.shadowOpacity = 1
        self.layer.shouldRasterize = false
        self.layer.masksToBounds = false
    }
}

extension UIView {
    @IBInspectable var cornerRadius: CGFloat {
        get {
            return layer.cornerRadius
        }
        set {
            layer.cornerRadius = newValue
            layer.masksToBounds = newValue > 0
        }
    }
}

extension Double {
    func truncate(places : Int)-> Double
   {
       return Double(floor(pow(10.0, Double(places)) * self)/pow(10.0, Double(places)))
   }
}

extension UIDevice {
    var hasNotch: Bool {
        let bottom = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0
        return bottom > 0
    }
}

extension UIColor {
    static let jobStatusInprogressColor = UIColor(red:0.97, green:0.44, blue:0, alpha:1)
    static let jobStatusUpcomingColor = UIColor(red:0.97, green:0.71, blue:0, alpha:1)
    static let jobStatusCompletedColor = UIColor(rgb: 0x00B6C8)
}

extension UIColor {
    convenience init(rgb: UInt) {
       self.init(red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0, green: CGFloat((rgb & 0x00FF00) >> 8) / 255.0, blue: CGFloat(rgb & 0x0000FF) / 255.0, alpha: CGFloat(1.0))
    }
}

// MARK: - Open Sans Variable Font (OpenSans-VariableFont_wdth,wght.ttf)
extension UIFont {
    /// Uses Open Sans variable font when available; falls back to system font.
    static func openSans(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        let namesToTry = ["Open Sans", "OpenSans", "OpenSans-VariableFont_wdth,wght"]
        guard let name = namesToTry.first(where: { UIFont(name: $0, size: size) != nil }),
              let baseFont = UIFont(name: name, size: size) else {
            return .systemFont(ofSize: size, weight: weight)
        }
        if weight == .regular {
            return baseFont
        }
        let trait: [UIFontDescriptor.TraitKey: Any] = [.weight: weight]
        let descriptor = baseFont.fontDescriptor.addingAttributes([.traits: trait])
        return UIFont(descriptor: descriptor, size: size)
    }
}

extension UINavigationController {
    func setBackgroundImage(_ image: UIImage) {
        navigationBar.isTranslucent = true
        navigationBar.barStyle = .blackTranslucent

        let imageView = UIImageView(image: image)
        imageView.contentMode = .redraw
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false

        view.insertSubview(imageView, belowSubview: navigationBar)
        NSLayoutConstraint.activate([
            imageView.leftAnchor.constraint(equalTo: view.leftAnchor),
            imageView.rightAnchor.constraint(equalTo: view.rightAnchor),
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: navigationBar.bottomAnchor)
        ])
    }
}
