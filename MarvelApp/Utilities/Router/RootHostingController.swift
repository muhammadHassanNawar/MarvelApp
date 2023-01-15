//
//  RootHostingController.swift
//  FootballCompetitions
//
//  Created by Mohamed Hassan Nawar on 05/01/2023.
//

import SwiftUI

// MARK: - RootHostingController
//
/// Custom UIHostingController to override preferredStatusBarStyle
///
class RootHostingController<Content>: UIHostingController<Content> where Content: View {
    private var internalStyle = UIStatusBarStyle.default
    @objc override dynamic var preferredStatusBarStyle: UIStatusBarStyle {
        get { internalStyle }
        set { internalStyle = newValue
            self.setNeedsStatusBarAppearanceUpdate() }
    }
    override init(rootView: Content) {
        super.init(rootView: rootView)
        
        LocalStatusBarStyleKey.defaultValue.getter = { self.preferredStatusBarStyle }
        LocalStatusBarStyleKey.defaultValue.setter = { self.preferredStatusBarStyle = $0 }
    }
    
    @available(*, unavailable)
    @objc
    required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
