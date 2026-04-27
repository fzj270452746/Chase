//
//  GameVC.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit

class GameVC: UIViewController {
    
    var gameSettings = GameSettings()
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    private let backButton = UIButton(type: .custom)
    private let targetTileImageView = UIImageView()
    private let secondaryTargetTileImageView = UIImageView()
    private var targetTileCenterXConstraint: NSLayoutConstraint?
    private var targetTileTrailingConstraint: NSLayoutConstraint?
    private var secondaryTargetLeadingConstraint: NSLayoutConstraint?
    private let targetLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let targetLabelContainer = UIView()
    private let targetLabelBackgroundImageView = UIImageView()
    private let scoreLabel = UILabel()
    private let scoreLabelContainer = UIView()
    private let timerLabel = UILabel()
    private let timerLabelContainer = UIView()
    private let countdownLabel = UILabel()
    private let judgeButtonsContainer = UIStackView()
    private let judgeYesButton = UIButton(type: .system)
    private let judgeNoButton = UIButton(type: .system)
    private var countdownTimer: Timer?
    private var countdownValue = 5
    
    private var mahjongTileImageViews: [UIImageView] = []
    private var mahjongTileContainers: [UIView] = []
    
    private var currentScore = 0
    private var gameTimer: Timer?
    private var gameStartTime: Date?
    private var targetTileIndex = 0
    private var secondaryTargetTileIndex: Int?
    private var actualPositions: [Int] = []
    private var mahjongTileImageNames: [String] = []
    private var promptTileName: String?
    private var promptIsOriginalTarget = true
    private var selectedSequence: [Int] = []
    
    private var isAnimating = false
    private var gameStarted = false
    private var roundsCompleted = 0
    private var correctAnswers = 0
    private var totalAttempts = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupBackButton()
        setupTargetTileView()
        setupScoreAndTimerLabels()
        setupJudgeButtons()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if mahjongTileContainers.isEmpty {
            setupMahjongTiles()
            startNewRound()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        gameTimer?.invalidate()
        countdownTimer?.invalidate()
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
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.6)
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
    
    private func setupTargetTileView() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let targetTileWidth: CGFloat = isIPad ? 90 : 72
        let targetTileHeight: CGFloat = targetTileWidth * 1.42
        let targetLabelContainerWidth: CGFloat = isIPad ? 280 : 230
        let targetLabelContainerHeight: CGFloat = isIPad ? 100 : 84
        let horizontalPadding: CGFloat = isIPad ? 26 : 20
        let verticalPadding: CGFloat = isIPad ? 10 : 8
        
        targetLabel.font = UIFont.systemFont(ofSize: isIPad ? 26 : 19, weight: .semibold)
        targetLabel.textColor = .white
        targetLabel.textAlignment = .center
        targetLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.font = UIFont.systemFont(ofSize: isIPad ? 16 : 12, weight: .medium)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.88)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 3
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.minimumScaleFactor = 0.8
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        targetLabelBackgroundImageView.image = UIImage(named: "button3")
        targetLabelBackgroundImageView.contentMode = .scaleToFill
        targetLabelBackgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        targetLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        targetLabelContainer.addSubview(targetLabelBackgroundImageView)
        targetLabelContainer.addSubview(targetLabel)
        targetLabelContainer.addSubview(subtitleLabel)
        
        targetTileImageView.contentMode = .scaleAspectFill
        targetTileImageView.clipsToBounds = true
        targetTileImageView.layer.cornerRadius = 4.2
        targetTileImageView.translatesAutoresizingMaskIntoConstraints = false
        
        secondaryTargetTileImageView.contentMode = .scaleAspectFill
        secondaryTargetTileImageView.clipsToBounds = true
        secondaryTargetTileImageView.layer.cornerRadius = 4.2
        secondaryTargetTileImageView.translatesAutoresizingMaskIntoConstraints = false
        secondaryTargetTileImageView.isHidden = true
        
        countdownLabel.font = UIFont.systemFont(ofSize: isIPad ? 34 : 28, weight: .bold)
        countdownLabel.textColor = .systemRed
        countdownLabel.textAlignment = .center
        countdownLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(targetLabelContainer)
        view.addSubview(targetTileImageView)
        view.addSubview(secondaryTargetTileImageView)
        view.addSubview(countdownLabel)
        
        NSLayoutConstraint.activate([
            targetLabelBackgroundImageView.topAnchor.constraint(equalTo: targetLabelContainer.topAnchor),
            targetLabelBackgroundImageView.leadingAnchor.constraint(equalTo: targetLabelContainer.leadingAnchor),
            targetLabelBackgroundImageView.trailingAnchor.constraint(equalTo: targetLabelContainer.trailingAnchor),
            targetLabelBackgroundImageView.bottomAnchor.constraint(equalTo: targetLabelContainer.bottomAnchor),
            
            targetLabel.topAnchor.constraint(equalTo: targetLabelContainer.topAnchor, constant: verticalPadding),
            targetLabel.leadingAnchor.constraint(equalTo: targetLabelContainer.leadingAnchor, constant: horizontalPadding),
            targetLabel.trailingAnchor.constraint(equalTo: targetLabelContainer.trailingAnchor, constant: -horizontalPadding),
            
            subtitleLabel.topAnchor.constraint(equalTo: targetLabel.bottomAnchor, constant: 10),
            subtitleLabel.leadingAnchor.constraint(equalTo: targetLabelContainer.leadingAnchor, constant: 10),
            subtitleLabel.trailingAnchor.constraint(equalTo: targetLabelContainer.trailingAnchor, constant: -10)
        ])
        
        if gameSettings.gameMode == .vertical {
            targetTileTrailingConstraint = targetTileImageView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: isIPad ? -60 : -36)
            NSLayoutConstraint.activate([
                targetLabelContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                targetLabelContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 90 : 90),
                targetLabelContainer.widthAnchor.constraint(equalToConstant: targetLabelContainerWidth),
                targetLabelContainer.heightAnchor.constraint(equalToConstant: targetLabelContainerHeight),
                
                targetTileImageView.widthAnchor.constraint(equalToConstant: targetTileWidth),
                targetTileImageView.heightAnchor.constraint(equalToConstant: targetTileHeight),
                targetTileTrailingConstraint!,
                targetTileImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: isIPad ? -40 : -30),
                
                secondaryTargetTileImageView.widthAnchor.constraint(equalToConstant: targetTileWidth),
                secondaryTargetTileImageView.heightAnchor.constraint(equalToConstant: targetTileHeight),
                secondaryTargetTileImageView.trailingAnchor.constraint(equalTo: targetTileImageView.trailingAnchor),
                secondaryTargetTileImageView.topAnchor.constraint(equalTo: targetTileImageView.bottomAnchor, constant: 12),
                
                countdownLabel.centerXAnchor.constraint(equalTo: targetTileImageView.centerXAnchor),
                countdownLabel.centerYAnchor.constraint(equalTo: targetTileImageView.centerYAnchor)
            ])
        } else {
            targetTileCenterXConstraint = targetTileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
            secondaryTargetLeadingConstraint = secondaryTargetTileImageView.leadingAnchor.constraint(equalTo: targetTileImageView.trailingAnchor, constant: 16)
            NSLayoutConstraint.activate([
                targetLabelContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                targetLabelContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 90 : 90),
                targetLabelContainer.widthAnchor.constraint(equalToConstant: targetLabelContainerWidth),
                targetLabelContainer.heightAnchor.constraint(equalToConstant: targetLabelContainerHeight),
                
                targetTileImageView.topAnchor.constraint(equalTo: targetLabelContainer.bottomAnchor, constant: isIPad ? 18 : 14),
                targetTileImageView.widthAnchor.constraint(equalToConstant: targetTileWidth),
                targetTileImageView.heightAnchor.constraint(equalToConstant: targetTileHeight),
                targetTileCenterXConstraint!,
                
                secondaryTargetTileImageView.topAnchor.constraint(equalTo: targetTileImageView.topAnchor),
                secondaryTargetLeadingConstraint!,
                secondaryTargetTileImageView.widthAnchor.constraint(equalToConstant: targetTileWidth),
                secondaryTargetTileImageView.heightAnchor.constraint(equalToConstant: targetTileHeight),
                
                countdownLabel.centerXAnchor.constraint(equalTo: targetTileImageView.centerXAnchor),
                countdownLabel.centerYAnchor.constraint(equalTo: targetTileImageView.centerYAnchor)
            ])
        }
    }
    
    private func setupScoreAndTimerLabels() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        scoreLabel.text = "Score: 0"
        scoreLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        
        scoreLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        scoreLabelContainer.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        scoreLabelContainer.layer.cornerRadius = 10
        scoreLabelContainer.addSubview(scoreLabel)
        view.addSubview(scoreLabelContainer)
        
        timerLabel.text = "Time: 0s"
        timerLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        timerLabel.textColor = .white
        timerLabel.textAlignment = .center
        timerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        timerLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        timerLabelContainer.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        timerLabelContainer.layer.cornerRadius = 10
        timerLabelContainer.addSubview(timerLabel)
        view.addSubview(timerLabelContainer)
        
        let labelPadding: CGFloat = isIPad ? 16 : 12
        NSLayoutConstraint.activate([
            scoreLabelContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: isIPad ? -30 : -20),
            scoreLabelContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 24 : 16),
            scoreLabelContainer.widthAnchor.constraint(greaterThanOrEqualToConstant: isIPad ? 120 : 100),
            
            scoreLabel.topAnchor.constraint(equalTo: scoreLabelContainer.topAnchor, constant: labelPadding / 2),
            scoreLabel.leadingAnchor.constraint(equalTo: scoreLabelContainer.leadingAnchor, constant: labelPadding),
            scoreLabel.trailingAnchor.constraint(equalTo: scoreLabelContainer.trailingAnchor, constant: -labelPadding),
            scoreLabel.bottomAnchor.constraint(equalTo: scoreLabelContainer.bottomAnchor, constant: -labelPadding / 2),
            scoreLabel.heightAnchor.constraint(equalToConstant: isIPad ? 40 : 32),
            
            timerLabelContainer.trailingAnchor.constraint(equalTo: scoreLabelContainer.leadingAnchor, constant: isIPad ? -16 : -12),
            timerLabelContainer.topAnchor.constraint(equalTo: scoreLabelContainer.topAnchor),
            timerLabelContainer.widthAnchor.constraint(greaterThanOrEqualToConstant: isIPad ? 120 : 100),
            
            timerLabel.topAnchor.constraint(equalTo: timerLabelContainer.topAnchor, constant: labelPadding / 2),
            timerLabel.leadingAnchor.constraint(equalTo: timerLabelContainer.leadingAnchor, constant: labelPadding),
            timerLabel.trailingAnchor.constraint(equalTo: timerLabelContainer.trailingAnchor, constant: -labelPadding),
            timerLabel.bottomAnchor.constraint(equalTo: timerLabelContainer.bottomAnchor, constant: -labelPadding / 2),
            timerLabel.heightAnchor.constraint(equalToConstant: isIPad ? 40 : 32)
        ])
    }
    
    private func setupJudgeButtons() {
        judgeButtonsContainer.axis = .horizontal
        judgeButtonsContainer.spacing = 16
        judgeButtonsContainer.distribution = .fillEqually
        judgeButtonsContainer.translatesAutoresizingMaskIntoConstraints = false
        judgeButtonsContainer.isHidden = true
        view.addSubview(judgeButtonsContainer)
        
        configureJudgeButton(judgeYesButton, title: "Yes", color: .systemGreen, action: #selector(judgeYesTapped))
        configureJudgeButton(judgeNoButton, title: "No", color: .systemOrange, action: #selector(judgeNoTapped))
        judgeButtonsContainer.addArrangedSubview(judgeYesButton)
        judgeButtonsContainer.addArrangedSubview(judgeNoButton)
        
        NSLayoutConstraint.activate([
            judgeButtonsContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            judgeButtonsContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -28),
            judgeButtonsContainer.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.65),
            judgeButtonsContainer.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func configureJudgeButton(_ button: UIButton, title: String, color: UIColor, action: Selector) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.backgroundColor = color.withAlphaComponent(0.9)
        button.layer.cornerRadius = 14
        button.addTarget(self, action: action, for: .touchUpInside)
    }
    
    private func setupMahjongTiles() {
        for container in mahjongTileContainers {
            container.removeFromSuperview()
        }
        
        mahjongTileImageViews.removeAll()
        mahjongTileContainers.removeAll()
        actualPositions = Array(0..<gameSettings.tileCount)
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        let tileCount = gameSettings.tileCount
        
        if gameSettings.gameMode == .horizontal {
            let horizontalPadding: CGFloat = isIPad ? 80 : 40
            let availableWidth = screenWidth - horizontalPadding * 2
            let spacing: CGFloat = isIPad ? 50 : min(30, availableWidth * 0.08)
            let maxTileWidth: CGFloat = isIPad ? 200 : 150
            let calculatedTileWidth = (availableWidth - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileWidth = min(calculatedTileWidth, maxTileWidth)
            let tileHeight = tileWidth * 1.42
            let startX = (screenWidth - (tileWidth * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for i in 0..<tileCount {
                let containerView = UIView()
                containerView.translatesAutoresizingMaskIntoConstraints = false
                containerView.backgroundColor = .clear
                
                let imageView = UIImageView()
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                imageView.layer.cornerRadius = 4.2
                imageView.isUserInteractionEnabled = true
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.tag = i
                
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tileTapped(_:)))
                imageView.addGestureRecognizer(tapGesture)
                
                containerView.addSubview(imageView)
                view.addSubview(containerView)
                
                mahjongTileImageViews.append(imageView)
                mahjongTileContainers.append(containerView)
                
                NSLayoutConstraint.activate([
                    containerView.widthAnchor.constraint(equalToConstant: tileWidth),
                    containerView.heightAnchor.constraint(equalToConstant: tileHeight),
                    containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: startX + CGFloat(i) * (tileWidth + spacing)),
                    containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: isIPad ? 110 : 90),
                    
                    imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
                    imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                    imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
                    imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
                ])
            }
        } else {
            let verticalPadding: CGFloat = isIPad ? 100 : 60
            let availableHeight = screenHeight - verticalPadding * 2
            let spacing: CGFloat = isIPad ? 40 : 30
            let maxTileHeight: CGFloat = isIPad ? 250 : 180
            let calculatedTileHeight = (availableHeight - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileHeight = min(calculatedTileHeight, maxTileHeight) / 1.3
            let tileWidth = tileHeight / 1.42
            let startY = (screenHeight - (tileHeight * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for i in 0..<tileCount {
                let containerView = UIView()
                containerView.translatesAutoresizingMaskIntoConstraints = false
                containerView.backgroundColor = .clear
                
                let imageView = UIImageView()
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                imageView.layer.cornerRadius = 4.2
                imageView.isUserInteractionEnabled = true
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.tag = i
                
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tileTapped(_:)))
                imageView.addGestureRecognizer(tapGesture)
                
                containerView.addSubview(imageView)
                view.addSubview(containerView)
                
                mahjongTileImageViews.append(imageView)
                mahjongTileContainers.append(containerView)
                
                NSLayoutConstraint.activate([
                    containerView.widthAnchor.constraint(equalToConstant: tileWidth),
                    containerView.heightAnchor.constraint(equalToConstant: tileHeight),
                    containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: isIPad ? 60 : 40),
                    containerView.topAnchor.constraint(equalTo: view.topAnchor, constant: startY + CGFloat(i) * (tileHeight + spacing)),
                    
                    imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
                    imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                    imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
                    imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
                ])
            }
        }
    }
    
    private func startNewRound() {
        guard mahjongTileImageViews.count == gameSettings.tileCount else {
            setupMahjongTiles()
            return
        }
        
        actualPositions = Array(0..<gameSettings.tileCount)
        selectedSequence.removeAll()
        judgeButtonsContainer.isHidden = true
        gameStarted = false
        isAnimating = false
        
        mahjongTileImageNames = generateRandomTileNames()
        targetTileIndex = Int.random(in: 0..<gameSettings.tileCount)
        secondaryTargetTileIndex = nil
        promptTileName = nil
        promptIsOriginalTarget = true
        
        if gameSettings.gameplayStyle == .doubleTarget {
            secondaryTargetTileIndex = randomIndex(excluding: [targetTileIndex])
        }
        
        if gameSettings.gameplayStyle == .judge {
            promptIsOriginalTarget = Bool.random()
            if promptIsOriginalTarget {
                promptTileName = mahjongTileImageNames[targetTileIndex]
            } else {
                promptTileName = randomDifferentTileName(excluding: Set(mahjongTileImageNames))
            }
        }
        
        updateTopPromptForMemorizePhase()
        
        for (index, imageView) in mahjongTileImageViews.enumerated() {
            imageView.image = UIImage(named: mahjongTileImageNames[index])
            imageView.alpha = 1.0
        }
        
        resetTilePositions()
        startCountdown()
    }
    
    private func updateTopPromptForMemorizePhase() {
        secondaryTargetTileImageView.isHidden = true
        updateTargetTileLayoutForCurrentStyle()
        switch gameSettings.gameplayStyle {
        case .classic:
            targetLabel.text = "Target"
            subtitleLabel.text = "Remember this exact tile"
            targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
        case .judge:
            targetLabel.text = "Judge Target"
            subtitleLabel.text = "Remember it, then answer Yes / No"
            targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
        case .doubleTarget:
            targetLabel.text = "Target 1 → 2"
            subtitleLabel.text = "Tap them in order after shuffle"
            targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
            if let secondaryTargetTileIndex {
                secondaryTargetTileImageView.image = UIImage(named: mahjongTileImageNames[secondaryTargetTileIndex])
                secondaryTargetTileImageView.isHidden = false
            }
        case .reverse:
            targetLabel.text = "Avoid This"
            subtitleLabel.text = "Tap any tile except the target"
            targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
        case .match:
            targetLabel.text = "Match Type"
            subtitleLabel.text = "Find tiles in the same group"
            targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
        }
    }
    
    private func updateTopPromptForAnswerPhase() {
        updateTargetTileLayoutForCurrentStyle()
        switch gameSettings.gameplayStyle {
        case .judge:
            targetLabel.text = "Same Tile?"
            subtitleLabel.text = "Is this the original target?"
            if let promptTileName {
                targetTileImageView.image = UIImage(named: promptTileName)
            }
            secondaryTargetTileImageView.isHidden = true
            judgeButtonsContainer.isHidden = false
        case .doubleTarget:
            targetLabel.text = "Tap 1 → 2"
            subtitleLabel.text = "Select both targets in order"
        case .reverse:
            targetLabel.text = "Do Not Tap"
            subtitleLabel.text = "Avoid the shown tile"
        case .match:
            targetLabel.text = "Match Group"
            subtitleLabel.text = "Tap tiles from same type / color"
        case .classic:
            targetLabel.text = "Target"
            subtitleLabel.text = "Find the same tile"
        }
    }

    private func updateTargetTileLayoutForCurrentStyle() {
        let isDoubleTarget = gameSettings.gameplayStyle == .doubleTarget
        if gameSettings.gameMode == .horizontal {
            let horizontalOffset: CGFloat = isDoubleTarget ? -44 : 0
            targetTileCenterXConstraint?.constant = horizontalOffset
            secondaryTargetLeadingConstraint?.constant = 16
        }
        countdownLabel.textAlignment = .center
        view.layoutIfNeeded()
    }
    
    private func startCountdown() {
        countdownValue = 5
        countdownLabel.text = "\(countdownValue)"
        countdownLabel.alpha = 1.0
        countdownLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        UIView.animate(withDuration: 0.3) {
            self.countdownLabel.transform = .identity
        }
        
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            self.countdownValue -= 1
            if self.countdownValue > 0 {
                self.countdownLabel.text = "\(self.countdownValue)"
                self.countdownLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
                UIView.animate(withDuration: 0.3) {
                    self.countdownLabel.transform = .identity
                }
            } else {
                self.countdownLabel.text = "GO!"
                self.countdownLabel.textColor = .systemGreen
                self.countdownLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
                UIView.animate(withDuration: 0.3, animations: {
                    self.countdownLabel.transform = .identity
                }) { _ in
                    UIView.animate(withDuration: 0.5, delay: 0.3, options: [], animations: {
                        self.countdownLabel.alpha = 0
                    }) { _ in
                        self.countdownLabel.textColor = .systemRed
                        self.hideTilesAndStartShuffling()
                    }
                }
                timer.invalidate()
            }
        }
    }
    
    private func resetTilePositions() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        let tileCount = gameSettings.tileCount
        
        if gameSettings.gameMode == .horizontal {
            let horizontalPadding: CGFloat = isIPad ? 80 : 40
            let availableWidth = screenWidth - horizontalPadding * 2
            let spacing: CGFloat = isIPad ? 50 : min(30, availableWidth * 0.08)
            let maxTileWidth: CGFloat = isIPad ? 200 : 150
            let calculatedTileWidth = (availableWidth - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileWidth = min(calculatedTileWidth, maxTileWidth)
            let startX = (screenWidth - (tileWidth * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for (index, container) in mahjongTileContainers.enumerated() {
                let newCenterX = startX + tileWidth / 2 + CGFloat(index) * (tileWidth + spacing)
                container.center = CGPoint(x: newCenterX, y: view.center.y + (isIPad ? 110 : 90))
            }
        } else {
            let verticalPadding: CGFloat = isIPad ? 100 : 60
            let availableHeight = screenHeight - verticalPadding * 2
            let spacing: CGFloat = isIPad ? 40 : 30
            let maxTileHeight: CGFloat = isIPad ? 250 : 180
            let calculatedTileHeight = (availableHeight - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileHeight = min(calculatedTileHeight, maxTileHeight) / 1.3
            let tileWidth = tileHeight / 1.42
            let startY = (screenHeight - (tileHeight * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for (index, container) in mahjongTileContainers.enumerated() {
                let newCenterY = startY + tileHeight / 2 + CGFloat(index) * (tileHeight + spacing)
                container.center = CGPoint(x: isIPad ? 60 : 40 + tileWidth / 2, y: newCenterY)
            }
        }
    }
    
    private func generateRandomTileNames() -> [String] {
        var selectedNames: [String] = []
        var usedIndices = Set<Int>()
        
        while selectedNames.count < gameSettings.tileCount {
            let randomIndex = Int.random(in: 0...26)
            if !usedIndices.contains(randomIndex) {
                usedIndices.insert(randomIndex)
                selectedNames.append("ture \(randomIndex)")
            }
        }
        
        return selectedNames
    }
    
    private func hideTilesAndStartShuffling() {
        UIView.animate(withDuration: 0.3, animations: { [weak self] in
            guard let self = self else { return }
            for imageView in self.mahjongTileImageViews {
                imageView.alpha = 0.5
            }
        }) { [weak self] _ in
            guard let self = self else { return }
            for imageView in self.mahjongTileImageViews {
                imageView.image = UIImage(named: "mjbei")
                imageView.alpha = 1.0
            }
            
            self.gameStarted = true
            if self.gameStartTime == nil {
                self.gameStartTime = Date()
                self.startTimer()
            }
            self.performShufflingAnimations()
        }
    }
    
    private func performShufflingAnimations() {
        isAnimating = true
        let shuffleCount = gameSettings.speed.shuffleCount
        var currentShuffle = 0
        
        func performNextShuffle() {
            guard currentShuffle < shuffleCount else {
                isAnimating = false
                updateTopPromptForAnswerPhase()
                return
            }
            
            swapTilesRandomly()
            currentShuffle += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + gameSettings.speed.shuffleSpeed) {
                performNextShuffle()
            }
        }
        
        performNextShuffle()
    }
    
    private func swapTilesRandomly() {
        let positions = Array(0..<gameSettings.tileCount).shuffled()
        guard positions.count >= 2 else { return }
        swapTilePositions(from: positions[0], to: positions[1])
    }
    
    private func swapTilePositions(from firstIndex: Int, to secondIndex: Int) {
        guard firstIndex < mahjongTileContainers.count && secondIndex < mahjongTileContainers.count else { return }
        guard firstIndex != secondIndex else { return }
        
        let firstContainer = mahjongTileContainers[firstIndex]
        let secondContainer = mahjongTileContainers[secondIndex]
        let firstCenter = firstContainer.center
        let secondCenter = secondContainer.center
        
        UIView.animate(withDuration: gameSettings.speed.shuffleSpeed, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
            firstContainer.center = secondCenter
            secondContainer.center = firstCenter
        }
        
        let temp = actualPositions[firstIndex]
        actualPositions[firstIndex] = actualPositions[secondIndex]
        actualPositions[secondIndex] = temp
    }
    
    @objc private func tileTapped(_ gesture: UITapGestureRecognizer) {
        guard gameStarted && !isAnimating else { return }
        guard gameSettings.gameplayStyle != .judge else { return }
        guard let tappedImageView = gesture.view as? UIImageView else { return }
        
        let tappedIndex = tappedImageView.tag
        revealTile(at: tappedIndex)
        evaluateTap(at: tappedIndex)
    }

    private func revealTile(at tappedIndex: Int) {
        guard tappedIndex >= 0, tappedIndex < actualPositions.count else { return }
        let tileIndex = actualPositions[tappedIndex]
        guard tappedIndex < mahjongTileImageViews.count, tileIndex < mahjongTileImageNames.count else { return }
        
        let tappedImageView = mahjongTileImageViews[tappedIndex]
        let revealedImage = UIImage(named: mahjongTileImageNames[tileIndex])
        UIView.transition(with: tappedImageView, duration: 0.2, options: .transitionFlipFromLeft) {
            tappedImageView.image = revealedImage
        }
    }
    
    private func evaluateTap(at tappedIndex: Int) {
        totalAttempts += 1
        
        switch gameSettings.gameplayStyle {
        case .classic:
            let correctPosition = actualPositions.firstIndex(of: targetTileIndex)
            completeRound(isCorrect: tappedIndex == correctPosition, successText: "Correct! +10", failureText: "Wrong! -5")
        case .reverse:
            let forbiddenPosition = actualPositions.firstIndex(of: targetTileIndex)
            completeRound(isCorrect: tappedIndex != forbiddenPosition, successText: "Safe Choice! +10", failureText: "Caught! -5")
        case .doubleTarget:
            handleDoubleTargetTap(tappedIndex)
        case .match:
            let tappedTileIndex = actualPositions[tappedIndex]
            let isCorrect = tileGroup(for: mahjongTileImageNames[tappedTileIndex]) == tileGroup(for: mahjongTileImageNames[targetTileIndex])
            completeRound(isCorrect: isCorrect, successText: "Matched! +10", failureText: "Wrong Group! -5")
        case .judge:
            break
        }
    }
    
    private func handleDoubleTargetTap(_ tappedIndex: Int) {
        let expectedTargets = [targetTileIndex] + (secondaryTargetTileIndex.map { [$0] } ?? [])
        let expectedOrder = expectedTargets.compactMap { $0 }
        let tappedTileIndex = actualPositions[tappedIndex]
        let nextExpectedIndex = selectedSequence.count
        
        guard nextExpectedIndex < expectedOrder.count else { return }
        let expectedTileIndex = expectedOrder[nextExpectedIndex]
        
        if tappedTileIndex == expectedTileIndex {
            selectedSequence.append(tappedTileIndex)
            if selectedSequence.count == expectedOrder.count {
                completeRound(isCorrect: true, successText: "Perfect Sequence! +15", failureText: "Sequence Failed! -5", scoreDelta: 15)
            } else {
                showTransientFeedback(message: "Good! Now tap the second target", color: UIColor.systemBlue.withAlphaComponent(0.85))
            }
        } else {
            completeRound(isCorrect: false, successText: "Perfect Sequence! +15", failureText: "Sequence Failed! -5")
        }
    }
    
    @objc private func judgeYesTapped() {
        handleJudgeAnswer(answerYes: true)
    }
    
    @objc private func judgeNoTapped() {
        handleJudgeAnswer(answerYes: false)
    }
    
    private func handleJudgeAnswer(answerYes: Bool) {
        guard gameStarted && !isAnimating && gameSettings.gameplayStyle == .judge else { return }
        totalAttempts += 1
        completeRound(isCorrect: answerYes == promptIsOriginalTarget, successText: "Sharp Eye! +10", failureText: "Missed It! -5")
    }
    
    private func completeRound(isCorrect: Bool, successText: String, failureText: String, scoreDelta: Int = 10) {
        judgeButtonsContainer.isHidden = true
        if isCorrect {
            currentScore += scoreDelta
            correctAnswers += 1
            roundsCompleted += 1
            scoreLabel.text = "Score: \(currentScore)"
            showRoundFeedback(message: successText, color: UIColor.systemGreen.withAlphaComponent(0.8))
        } else {
            currentScore = max(0, currentScore - 5)
            scoreLabel.text = "Score: \(currentScore)"
            showRoundFeedback(message: failureText, color: UIColor.systemRed.withAlphaComponent(0.8))
        }
    }
    
    private func showRoundFeedback(message: String, color: UIColor) {
        let feedbackView = UIView()
        feedbackView.backgroundColor = color
        feedbackView.layer.cornerRadius = 12
        feedbackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(feedbackView)
        
        let feedbackLabel = UILabel()
        feedbackLabel.text = message
        feedbackLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        feedbackLabel.textColor = .white
        feedbackLabel.textAlignment = .center
        feedbackLabel.translatesAutoresizingMaskIntoConstraints = false
        feedbackView.addSubview(feedbackLabel)
        
        NSLayoutConstraint.activate([
            feedbackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            feedbackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            feedbackView.widthAnchor.constraint(equalToConstant: 230),
            feedbackView.heightAnchor.constraint(equalToConstant: 86),
            
            feedbackLabel.centerXAnchor.constraint(equalTo: feedbackView.centerXAnchor),
            feedbackLabel.centerYAnchor.constraint(equalTo: feedbackView.centerYAnchor)
        ])
        
        feedbackView.alpha = 0
        UIView.animate(withDuration: 0.3, animations: {
            feedbackView.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 0.5, options: [], animations: {
                feedbackView.alpha = 0
            }) { _ in
                feedbackView.removeFromSuperview()
                self.startNewRound()
            }
        }
    }
    
    private func showTransientFeedback(message: String, color: UIColor) {
        let feedbackLabel = UILabel()
        feedbackLabel.text = message
        feedbackLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        feedbackLabel.textColor = .white
        feedbackLabel.backgroundColor = color
        feedbackLabel.textAlignment = .center
        feedbackLabel.layer.cornerRadius = 12
        feedbackLabel.layer.masksToBounds = true
        feedbackLabel.alpha = 0
        feedbackLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(feedbackLabel)
        
        NSLayoutConstraint.activate([
            feedbackLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            feedbackLabel.bottomAnchor.constraint(equalTo: judgeButtonsContainer.topAnchor, constant: -16),
            feedbackLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 240),
            feedbackLabel.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        UIView.animate(withDuration: 0.25, animations: {
            feedbackLabel.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.25, delay: 0.8, options: [], animations: {
                feedbackLabel.alpha = 0
            }) { _ in
                feedbackLabel.removeFromSuperview()
            }
        }
    }
    
    private func startTimer() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.gameStartTime else { return }
            let elapsed = Int(Date().timeIntervalSince(startTime))
            self.timerLabel.text = "Time: \(elapsed)s"
        }
    }
    
    private func randomIndex(excluding excluded: [Int]) -> Int {
        let available = Array(0..<gameSettings.tileCount).filter { !excluded.contains($0) }
        return available.randomElement() ?? 0
    }
    
    private func randomDifferentTileName(excluding usedNames: Set<String>) -> String {
        while true {
            let imageName = "ture \(Int.random(in: 0...26))"
            if !usedNames.contains(imageName) {
                return imageName
            }
        }
    }
    
    private func tileGroup(for name: String) -> String {
        let value = tileNumericValue(from: name)
        switch value {
        case 0...8:
            return "bamboo"
        case 9...17:
            return "circle"
        default:
            return value % 2 == 0 ? "red" : "black"
        }
    }
    
    private func tileNumericValue(from name: String) -> Int {
        Int(name.split(separator: " ").last ?? "0") ?? 0
    }
    
    @objc private func backButtonTapped() {
        gameTimer?.invalidate()
        countdownTimer?.invalidate()
        dismiss(animated: true)
    }
}
