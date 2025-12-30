//
//  ForgotPassVC.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 28/05/2021.
//

import UIKit

class ForgotPassVC: UIViewController {
    @IBOutlet var btnReset: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }

    func initView() {
        // set data
    }

    @IBAction func onBtnReset(_: Any) {
        // next screen
        let vc = storyboard?.instantiateViewController(withIdentifier: "soft_vc") as! SoftOTPVC
        navigationController?.pushViewController(vc, animated: true)
    }
}
