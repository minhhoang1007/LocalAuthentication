//
//  ViewController.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 26/05/2021.
//

import LocalAuthentication
import UIKit

class ViewController: UIViewController {
    @IBOutlet var btnFaceID: UIButton!
    @IBOutlet var labelChange: UILabel!
    @IBOutlet var labelCurrent: UILabel!
    @IBOutlet var btnChange: UIButton!
    @IBOutlet var txtSecret: UITextView!
    @IBOutlet var btnTouchID: UIButton!
    @IBOutlet var switchFaceId: UISwitch!
    @IBOutlet var labelSwitch: UILabel!

    // var isFaceId = false;
    @Published var myswitctBool: Bool = false
    let context = LAContext()
    var error: NSError?
    let reason = "Identify yourself!"
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        changeLanguages()
        // face id
        myswitctBool = UserDefaults.standard.bool(forKey: "face_id") // this is how you retrieve the boo
        switchFaceId.setOn(myswitctBool, animated: true)

        title = LocalizationSystem.sharedInstance.localizedStringForKey(key: "nothing", comment: "")
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillHideNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(saveSecretMessage), name: UIApplication.willResignActiveNotification, object: nil)

        // check version OS device
        let os = ProcessInfo().operatingSystemVersion
        print("IOS Version: \(os.majorVersion)")
        switch (os.majorVersion, os.minorVersion, os.patchVersion) {
        case let (x, _, _) where x < 8:
            print("iOS < 8.0.0")

        case (8, 0, _):
            print("iOS >= 8.0.0, < 8.1.0")

        case (8, _, _):
            print("iOS >= 8.1.0, < 9.0")

        case (9, _, _):
            print("iOS >= 9.0.0")

        default:
            print("iOS >= 10.0.0")
        }
    }

    func initView() {}

    @IBAction func onChangeSwitch(_: Any) {
        if myswitctBool {
            UserDefaults.standard.set(false, forKey: "face_id")
            myswitctBool = false
            switchFaceId.setOn(false, animated: true)
        } else {
            // create the alert
            let alert = UIAlertController(title: "Message", message: "You want to active Face Id?", preferredStyle: UIAlertController.Style.alert)
            // add the actions (buttons)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: {
                _ in

                if self.context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &self.error) {
                    self.myswitctBool = true
                    UserDefaults.standard.set(true, forKey: "face_id")
                    self.switchFaceId.setOn(true, animated: true)
                } else {
                    // no biometry
                    let ac = UIAlertController(title: "Biometry unavailable", message: "You device is not configured for biometric authentication.", preferredStyle: .alert)
                    ac.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(ac, animated: true)
                    self.myswitctBool = false
                    UserDefaults.standard.set(false, forKey: "face_id")
                    self.switchFaceId.setOn(false, animated: true)
                }

            }))
            alert.addAction(UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel, handler: {
                _ in
                self.myswitctBool = false
                UserDefaults.standard.set(false, forKey: "face_id")
                self.switchFaceId.setOn(false, animated: true)
            }))
            // show the alert
            present(alert, animated: true, completion: nil)
        }
    }

    @IBAction func onBtnChange(_: Any) {
        if LocalizationSystem.sharedInstance.getLanguage() == "vi" {
            LocalizationSystem.sharedInstance.setLanguage(languageCode: "en")
        } else {
            LocalizationSystem.sharedInstance.setLanguage(languageCode: "vi")
        }
        changeLanguages()
        AlertFun.showAlert(title: "Message", message: "You change language success", in: self)
    }

    func changeLanguages() {
        // setting language
        labelCurrent.text = LocalizationSystem.sharedInstance.localizedStringForKey(key: "header_text", comment: "")
        labelChange.text = LocalizationSystem.sharedInstance.getLanguage()
        btnChange.setTitle(LocalizationSystem.sharedInstance.localizedStringForKey(key: "change_language", comment: ""), for: .normal)
        btnFaceID.setTitle(LocalizationSystem.sharedInstance.localizedStringForKey(key: "face_id", comment: ""), for: .normal)
        btnTouchID.setTitle(LocalizationSystem.sharedInstance.localizedStringForKey(key: "login", comment: ""), for: .normal)
        labelSwitch.text = LocalizationSystem.sharedInstance.localizedStringForKey(key: "face_id", comment: "")
        title = LocalizationSystem.sharedInstance.localizedStringForKey(key: "nothing", comment: "")
    }

    @IBAction func authenticateTapped(_: Any) {
        if myswitctBool {
            context.localizedFallbackTitle = "Please use you Passcode"
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) {
                [weak self] success, _ in
                DispatchQueue.main.async {
                    if success {
                        self?.unlockSecretMessage()
                        print("FaceId Success!")
                    } else {
                        // error
                        let ac = UIAlertController(title: "Authentication failed", message: "You could not be verified; please try again.", preferredStyle: .alert)
                        ac.addAction(UIAlertAction(title: "OK", style: .default))
                        self?.present(ac, animated: true)
                    }
                }
            }
        } else {
            let ac = UIAlertController(title: "Message", message: "Face ID turn off", preferredStyle: .alert)
            ac.addAction(UIAlertAction(title: "OK", style: .default))
            present(ac, animated: true)
        }
    }

    @IBAction func onBtnTouchID(_: Any) {
        // next screen
        let vc = storyboard?.instantiateViewController(withIdentifier: "login_vc") as! TouchViewController
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func adjustForKeyboard(notification: Notification) {
        guard let keyboardValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }

        let keyboardScreenEnd = keyboardValue.cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEnd, to: view.window)
        if notification.name == UIResponder.keyboardWillHideNotification {
            txtSecret.contentInset = .zero
        } else {
            txtSecret.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height - view.safeAreaInsets.bottom, right: 0)
        }
        txtSecret.scrollIndicatorInsets = txtSecret.contentInset
        let selectedRange = txtSecret.selectedRange
        txtSecret.scrollRangeToVisible(selectedRange)
    }

    func unlockSecretMessage() {
        txtSecret.isHidden = false
        title = LocalizationSystem.sharedInstance.localizedStringForKey(key: "recret", comment: "")
        txtSecret.text = KeychainWrapper.standard.string(forKey: "SecretMessage") ?? ""
        let vc = storyboard?.instantiateViewController(withIdentifier: "login_vc") as! TouchViewController
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func saveSecretMessage() {
        guard txtSecret.isHidden == false else { return }
        KeychainWrapper.standard.set(txtSecret.text, forKey: "SecretMessage")
        txtSecret.resignFirstResponder()
        txtSecret.isHidden = true
        title = LocalizationSystem.sharedInstance.localizedStringForKey(key: "nothing", comment: "")
    }
}
