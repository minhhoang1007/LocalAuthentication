//
//  TouchViewController.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 26/05/2021.
//
import LocalAuthentication
import UIKit

class TouchViewController: UIViewController {
    @IBOutlet var textNumber: UITextField!
    @IBOutlet var textPassword: UITextField!
    @IBOutlet var btnFaceId: UIImageView!
    @IBOutlet var labelWrong: UILabel!
    @IBOutlet var btnLogin: UIButton!
    @IBOutlet var imgFlag: UIImageView!
    @IBOutlet var labelLanguage: UILabel!
    @IBOutlet var labelForgot: UILabel!
    var contacts: [Accounts] = [
        Accounts(number: "0123456789", password: "hnag1234"),
        Accounts(number: "987654321", password: "1234hnag"),
        Accounts(number: "123456789", password: "hnag12345"),
    ]
    // bien check
    var isFaceLogin = false
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        initView()
    }

    func initView() {
        // setting textfield
        textNumber.setLeftImage(imageName: "phone.circle")
        textPassword.setLeftImage(imageName: "lock.fill")
        //
        labelWrong.isHidden = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        btnFaceId.addGestureRecognizer(tap)
        btnFaceId.isUserInteractionEnabled = true
        // function which is triggered when handleTap is called
        isFaceLogin = UserDefaults.standard.bool(forKey: "face_id")
        // tap forgot
        let forgot = UITapGestureRecognizer(target: self, action: #selector(handleForgot(_:)))
        labelForgot.addGestureRecognizer(forgot)
        labelForgot.isUserInteractionEnabled = true
    }

    @objc func handleForgot(_: UIGestureRecognizer) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "forgot_vc") as! ForgotPassVC
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func handleTap(_: UITapGestureRecognizer) {
        if isFaceLogin {
            let context = LAContext()
            var error: NSError?
            if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
                let reason = "Identify yourself!"
                context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) {
                    [weak self] success, _ in

                    DispatchQueue.main.async {
                        if success {
                            // self?.unlockSecretMessage()
                            print("FaceId Success!")
                            // AlertFun.showAlert(title: "Message", message: "Login Success", in: self!)
                            let vc = self?.storyboard?.instantiateViewController(withIdentifier: "tabbar_vc") as! TabBarVC
                            self?.navigationController?.pushViewController(vc, animated: true)
                        } else {
                            // error
                            let ac = UIAlertController(title: "Authentication failed", message: "You could not be verified; please try again.", preferredStyle: .alert)
                            ac.addAction(UIAlertAction(title: "OK", style: .default))
                            self?.present(ac, animated: true)
                        }
                    }
                }
            } else {
                // no biometry
                let ac = UIAlertController(title: "Biometry unavailable", message: "You device is not configured for biometric authentication.", preferredStyle: .alert)
                ac.addAction(UIAlertAction(title: "OK", style: .default))
                present(ac, animated: true)
            }
        } else {
            let ac = UIAlertController(title: "Message", message: "Face ID turn off", preferredStyle: .alert)
            ac.addAction(UIAlertAction(title: "OK", style: .default))
            present(ac, animated: true)
        }
    }

    func unlockSecretMessage() {
        print("Face Id Success")
    }

    @IBAction func onLoginTap(_: Any) {
        let userid = textNumber.userInput ?? ""
        let password = textPassword.userInput ?? ""
        switch (userid.isEmpty, password.isEmpty) {
        case (true, true):
            AlertFun.showAlert(title: "", message: "Please enter PhoneNumber & Password", in: self)
        case (true, _):
            AlertFun.showAlert(title: "", message: "Please enter PhoneNumber", in: self)
        case (_, true):
            AlertFun.showAlert(title: "", message: "Please enter Password", in: self)
        default:
            logInService(userid: userid, password: password)
        }
    }

    func logInService(userid: String, password: String) {
        for contact in contacts {
            if userid == contact.number && password == contact.password {
                AlertFun.showAlert(title: "", message: "Login Success", in: self)
            } else {
                labelWrong.isHidden = false
                AlertFun.showAlert(title: "", message: "Username or Password wrong", in: self)
            }
        }
    }
}

extension ViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField.text == textField.placeholder {
            textField.text = ""
        }
    }

    func textFieldDidEndEditing(_ textField: UITextField, reason _: UITextField.DidEndEditingReason) {
        if textField.text?.isEmpty ?? true {
            textField.text = textField.placeholder
        }
    }
}

class AlertFun {
    class func showAlert(title: String, message: String, in vc: UIViewController) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default, handler: nil))
        vc.present(alert, animated: true, completion: nil)
    }
}

extension UITextField {
    var userInput: String? { text == placeholder ? "" : text }
    func setLeftImage(imageName: String) {
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        imageView.image = UIImage(systemName: imageName)
        leftView = imageView
        leftViewMode = .always
    }
}

struct Accounts {
    var number: String
    var password: String
    init(number: String, password: String) {
        self.number = number
        self.password = password
    }
}
