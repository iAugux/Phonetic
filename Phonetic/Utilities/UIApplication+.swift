// Created by Augus on 10/2/21
// Copyright © 2021 Augus <iAugux@gmail.com>

import UIKit

extension UIApplication {
    var topMostViewController: UIViewController? {
        let windowScenes = connectedScenes.compactMap { $0 as? UIWindowScene }
        // External URL/shortcut launches can run before the scene transitions from inactive to active.
        let activeScene = windowScenes.first { $0.activationState == .foregroundActive }
            ?? windowScenes.first { $0.activationState == .foregroundInactive }
        let keyWindow = activeScene?.windows.first { $0.isKeyWindow } ?? activeScene?.windows.first
        var topController = keyWindow?.rootViewController
        while let presented = topController?.presentedViewController {
            topController = presented
        }
        return topController
    }

    func open(_ url: URL?) {
        guard let url else { return }
        open(url, options: [:], completionHandler: nil)
    }
}
