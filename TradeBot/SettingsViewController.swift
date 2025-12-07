//
//  SettingsViewController.swift
//  TradeBot
//
//  Created by Shashank Shukla on 07/12/25.
//
import UIKit

class SettingsViewController: UIViewController {
    private let paperSwitch = UISwitch()
    private let minLiquidityField = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        paperSwitch.isOn = TradeExecutor.shared.paperTradeMode
        paperSwitch.addTarget(self, action: #selector(paperChanged), for: .valueChanged)
        paperSwitch.translatesAutoresizingMaskIntoConstraints = false

        minLiquidityField.placeholder = "Min Liquidity USD"
        minLiquidityField.keyboardType = .decimalPad
        minLiquidityField.text = "\(Int(FilterEngine.shared.options.minLiquidityUSD))"
        minLiquidityField.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(paperSwitch)
        view.addSubview(minLiquidityField)

        NSLayoutConstraint.activate([
            paperSwitch.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            paperSwitch.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 20),

            minLiquidityField.topAnchor.constraint(equalTo: paperSwitch.bottomAnchor, constant: 20),
            minLiquidityField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 20),
            minLiquidityField.widthAnchor.constraint(equalToConstant: 200)
        ])

        let save = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveSettings))
        navigationItem.rightBarButtonItem = save
    }

    @objc private func paperChanged() {
        // local toggle only; persist if desired
    }

    @objc private func saveSettings() {
        if let val = Double(minLiquidityField.text ?? "") {
            FilterEngine.shared.options.minLiquidityUSD = val
        }
        TradeExecutor.shared.paperTradeMode = paperSwitch.isOn
        navigationController?.popViewController(animated: true)
    }
}
