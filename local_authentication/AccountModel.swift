//
//  AccountModel.swift
//  local_authentication
//
//  Created by Pham Hoang Minh on 26/05/2021.
//

import Foundation

class AccountModel {
    var number: Int
    var password: String
    init(number: Int, password: String) {
        self.number = number
        self.password = password
    }
}
