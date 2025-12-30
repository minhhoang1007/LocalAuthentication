//
//  HomeVC.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 31/05/2021.
//

import UIKit

class HomeVC: UIViewController {
    @IBOutlet var pageImage: UIPageControl!
    @IBOutlet var imgPage: UIImageView!

    var timer: Timer!
    var updateCounter: Int!

    override func viewDidLoad() {
        super.viewDidLoad()
        updateCounter = 0
        timer = Timer.scheduledTimer(timeInterval: 3.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
        // Do any additional setup after loading the view.
        pageImage.numberOfPages = 4
        pageImage.pageIndicatorTintColor = UIColor.white
        pageImage.currentPageIndicatorTintColor = UIColor.gray
    }

    @objc func updateTimer() {
        if updateCounter <= 3 {
            pageImage.currentPage = updateCounter
            imgPage.image = UIImage(named: "cat" + String(updateCounter + 1) + ".png")
            updateCounter = updateCounter + 1

        } else {
            updateCounter = 0
        }
    }

    @IBAction func changePage(_ sender: UIPageControl) {
        switch sender.currentPage {
        case 0:
            imgPage.image = UIImage(named: "cat1")
        case 1:
            imgPage.image = UIImage(named: "cat2")
        case 2:
            imgPage.image = UIImage(named: "cat3")
        default:
            imgPage.image = UIImage(named: "cat4")
        }
    }

    func initView() {
        // set data
    }
}
