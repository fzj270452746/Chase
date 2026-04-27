//
//  RecordVC.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit

class RecordVC: UIViewController {
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    private let backButton = UIButton(type: .custom)
    private let titleLabel = UILabel()
    private let tableView = UITableView()
    private let emptyStateLabel = UILabel()
    
    private var gameRecords: [GameRecordEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupBackButton()
        setupTitleLabel()
        setupTableView()
        setupEmptyStateLabel()
        loadGameRecords()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadGameRecords()
    }
    
    private func setupBackgroundView() {
        backgroundImageView.image = UIImage(named: "chaseImage")
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupOverlayView() {
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlayView)
        
        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupBackButton() {
        backButton.setImage(UIImage(systemName: "chevron.left.circle.fill"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        backButton.layer.cornerRadius = 20
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            backButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupTitleLabel() {
        titleLabel.text = "Game Records"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        titleLabel.font = UIFont.systemFont(ofSize: isIPad ? 42 : 32, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        titleLabel.layer.shadowOpacity = 0.8
        titleLabel.layer.shadowRadius = 4
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 30 : 20)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(RecordTableViewCell.self, forCellReuseIdentifier: "RecordCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let horizontalPadding: CGFloat = isIPad ? 100 : 20
        let topSpacing: CGFloat = isIPad ? 40 : 30
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: topSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: horizontalPadding),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -horizontalPadding),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupEmptyStateLabel() {
        emptyStateLabel.text = "No game records yet.\nStart playing to see your records here!"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        emptyStateLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 18, weight: .medium)
        emptyStateLabel.textColor = .white
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.isHidden = true
        view.addSubview(emptyStateLabel)
        
        let horizontalPadding: CGFloat = isIPad ? 100 : 40
        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: horizontalPadding),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -horizontalPadding)
        ])
    }
    
    private func loadGameRecords() {
        gameRecords = CoreDataManager.sharedInstance.fetchAllGameRecords()
        tableView.reloadData()
        emptyStateLabel.isHidden = !gameRecords.isEmpty
    }
    
    @objc private func backButtonTapped() {
        dismiss(animated: true)
    }
    
}

extension RecordVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return gameRecords.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RecordCell", for: indexPath) as! RecordTableViewCell
        let record = gameRecords[indexPath.row]
        cell.configure(with: record)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        return isIPad ? 120 : 100
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let record = gameRecords[indexPath.row]
            CoreDataManager.sharedInstance.deleteGameRecord(record)
            gameRecords.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
            emptyStateLabel.isHidden = !gameRecords.isEmpty
        }
    }
    
    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        return "Delete"
    }
    
}

class RecordTableViewCell: UITableViewCell {
    
    private let containerView = UIView()
    private let resultLabel = UILabel()
    private let scoreLabel = UILabel()
    private let timeLabel = UILabel()
    private let dateLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        containerView.layer.cornerRadius = isIPad ? 16 : 12
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        resultLabel.font = UIFont.systemFont(ofSize: isIPad ? 22 : 18, weight: .bold)
        resultLabel.textColor = .white
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(resultLabel)
        
        scoreLabel.font = UIFont.systemFont(ofSize: isIPad ? 20 : 16, weight: .semibold)
        scoreLabel.textColor = .white
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(scoreLabel)
        
        timeLabel.font = UIFont.systemFont(ofSize: isIPad ? 18 : 14, weight: .regular)
        timeLabel.textColor = .white
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(timeLabel)
        
        dateLabel.font = UIFont.systemFont(ofSize: isIPad ? 16 : 12, weight: .regular)
        dateLabel.textColor = .white
        dateLabel.alpha = 0.8
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(dateLabel)
        
        let verticalPadding: CGFloat = isIPad ? 16 : 12
        let horizontalPadding: CGFloat = isIPad ? 24 : 16
        let spacing: CGFloat = isIPad ? 12 : 8
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: spacing),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -spacing),
            
            resultLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: verticalPadding),
            resultLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: horizontalPadding),
            
            scoreLabel.topAnchor.constraint(equalTo: resultLabel.bottomAnchor, constant: spacing),
            scoreLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: horizontalPadding),
            
            timeLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: spacing / 2),
            timeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: horizontalPadding),
            
            dateLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: verticalPadding),
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -horizontalPadding)
        ])
    }
    
    func configure(with record: GameRecordEntity) {
        let isWin = record.isWin
        resultLabel.text = isWin ? "Victory ✓" : "Defeat ✗"
        resultLabel.textColor = isWin ? UIColor.systemGreen : UIColor.systemRed
        
        scoreLabel.text = "Score: \(record.finalScore)"
        
        let duration = Int(record.gameDuration)
        timeLabel.text = "Duration: \(duration)s"
        
        if let date = record.createdTimestamp {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            dateLabel.text = formatter.string(from: date)
        } else {
            dateLabel.text = ""
        }
    }
    
}
