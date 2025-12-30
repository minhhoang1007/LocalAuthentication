//
//  LocalizationSystem.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 26/05/2021.
//

import Foundation

class LocalizationSystem: NSObject {
    var bundle: Bundle!
    class var sharedInstance: LocalizationSystem {
        enum Singleton {
            static let instance: LocalizationSystem = .init()
        }
        return Singleton.instance
    }

    override init() {
        super.init()
        bundle = Bundle.main
    }

    func localizedStringForKey(key: String, comment: String) -> String {
        return bundle.localizedString(forKey: key, value: comment, table: nil)
    }

    func localizedImagePathForImg(imagename: String, type: String) -> String {
        guard let imagePath = bundle.path(forResource: imagename, ofType: type) else {
            return ""
        }
        return imagePath
    }

    // save language local
    func setLanguage(languageCode: String) {
        var appleLanguages = UserDefaults.standard.object(forKey: "AppleLanguages") as! [String]
        appleLanguages.remove(at: 0)
        appleLanguages.insert(languageCode, at: 0)
        UserDefaults.standard.set(appleLanguages, forKey: "AppleLanguages")
        UserDefaults.standard.synchronize() // needs restrat
        if let languageDirectoryPath = Bundle.main.path(forResource: languageCode, ofType: "lproj") {
            bundle = Bundle(path: languageDirectoryPath)
        } else {
            resetLocalization()
        }
    }

    func resetLocalization() {
        bundle = Bundle.main
    }

    // get language local
    func getLanguage() -> String {
        let appLanguages = UserDefaults.standard.object(forKey: "AppleLanguages") as! [String]
        let prefferedLanguage = appLanguages[0]
        return prefferedLanguage
    }
}
