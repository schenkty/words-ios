//
//  WordsAppCheckProviderFactory.swift
//  Words
//
//  Created by Ty Schenk on 2/28/25.
//

import Firebase
import FirebaseAppCheck

class WordsAppCheckProviderFactory: NSObject, AppCheckProviderFactory {
    #if targetEnvironment(simulator)
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
        return AppCheckDebugProvider(app: app)
    }
    #elseif os(iOS)
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
        return AppAttestProvider(app: app)
    }
    #elseif os(macOS)
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
        return DeviceCheckProvider(app: app)
    }
    #endif
}
