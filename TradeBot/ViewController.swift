//
//  ViewController.swift
//  TradeBot
//
//  Created by Shashank Shukla on 05/12/25.
//
import UIKit

class ViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var candidates: [TradeCandidate] = []
    private var trades: [TradeRecord] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MemeBot"
        view.backgroundColor = .red

        setupTable()
        setupNavBar()
        Storage.shared.loadTrades()
        trades = Storage.shared.allTrades()

        // Start scanner polling
        startScanner()
    }

    private func setupNavBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Settings", style: .plain, target: self, action: #selector(openSettings))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Paper", style: .plain, target: self, action: #selector(togglePaperMode))
    }

    @objc private func togglePaperMode() {
        TradeExecutor.shared.paperTradeMode.toggle()
        let text = TradeExecutor.shared.paperTradeMode ? "Paper ON" : "Paper OFF"
        navigationItem.leftBarButtonItem?.title = text
    }

    @objc private func openSettings() {
        let vc = SettingsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor),
            tableView.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func startScanner() {
        // Poll every 30 seconds — in a production app use BGTasks / Push / WebSocket for battery friendliness
        ScannerService.shared.pollForNewPairs(intervalSeconds: 30) { [weak self] pairs in
            Task { @MainActor in
                let candidates = FilterEngine.shared.filterPairs(pairs)
                self?.candidates = candidates
                self?.tableView.reloadData()
                // Optionally auto-execute top candidate
                if let first = candidates.first {
                    await self?.maybeExecute(candidate: first)
                }
            }
        }
    }

    private func maybeExecute(candidate: TradeCandidate) async {
        // Example: auto-buy if liquidity and age thresholds met (and paper trade is okay)
        guard !TradeExecutor.shared.paperTradeMode else { return }
        // Fetch private key from Keychain (placeholder key)
        guard let keyData = KeychainHelper.shared.read(key: "solana_private_key") else {
            print("No private key found — cannot execute.")
            return
        }
        // Example: buy with 0.05 SOL -> lamports = 0.05 * 1e9
        let lamports: UInt64 = UInt64(0.05 * 1_000_000_000)
        let rec = await TradeExecutor.shared.executeBuy(candidate: candidate, amountInLamports: lamports, payerPrivateKeyData: keyData)
        DispatchQueue.main.async {
            self.trades.append(rec)
            self.tableView.reloadData()
        }
    }
}

extension ViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { 2 } // candidates + trades
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? candidates.count : trades.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Candidates" : "Trades"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        if indexPath.section == 0 {
            let c = candidates[indexPath.row]
            cell.textLabel?.text = "\(c.symbol ?? c.mint) — Liquidity: $\(Int(c.liquidityUSD)) — Age: \(Int(c.ageSeconds))s"
            cell.accessoryType = .detailButton
        } else {
            let t = trades[indexPath.row]
            cell.textLabel?.text = "\(t.side.uppercased()) \(t.mint.prefix(6)).. at \(t.timestamp) — success: \(t.success)"
            cell.accessoryType = .none
        }
        return cell
    }
}


