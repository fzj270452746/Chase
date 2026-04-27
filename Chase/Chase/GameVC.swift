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
    private var targetTileCenterXConstraint: NSLayoutConstraint?
    private var targetTileTrailingConstraint: NSLayoutConstraint?
    private let targetLabel = UILabel()
    private let targetLabelContainer = UIView()
    private let targetLabelBackgroundImageView = UIImageView()
    private let scoreLabel = UILabel()
    private let scoreLabelContainer = UIView()
    private let timerLabel = UILabel()
    private let timerLabelContainer = UIView()
    private let countdownLabel = UILabel()
    private var countdownTimer: Timer?
    private var countdownValue = 5
    
    private var mahjongTileImageViews: [UIImageView] = []
    private var mahjongTileContainers: [UIView] = []
    
    private var currentScore = 0
    private var gameTimer: Timer?
    private var gameStartTime: Date?
    private var targetTileIndex = 0
    private var actualPositions: [Int] = [0, 1, 2]
    private var mahjongTileImageNames: [String] = []
    
    private var isAnimating = false
    private var gameStarted = false
    private var tilesShown = false
    private var roundsCompleted = 0
    private var correctAnswers = 0
    private var totalAttempts = 0
    
    private var crosswiseCoordinator: CrosswiseArrangementCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupBackButton()
        setupTargetTileView()
        setupScoreAndTimerLabels()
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
        targetLabel.text = "Target"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        targetLabel.font = UIFont.systemFont(ofSize: isIPad ? 28 : 20, weight: .semibold)
        targetLabel.textColor = .white
        targetLabel.textAlignment = .center
        targetLabel.translatesAutoresizingMaskIntoConstraints = false
        targetLabel.backgroundColor = .clear
        
        // 设置Target标签容器背景图片
        targetLabelBackgroundImageView.image = UIImage(named: "button3")
        targetLabelBackgroundImageView.contentMode = .scaleToFill
        targetLabelBackgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        targetLabelContainer.addSubview(targetLabelBackgroundImageView)
        
        targetLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        targetLabelContainer.backgroundColor = .clear
        targetLabelContainer.layer.cornerRadius = 12
        targetLabelContainer.layer.masksToBounds = true
        targetLabelContainer.addSubview(targetLabel)
        view.addSubview(targetLabelContainer)
        
        // 设置背景图片的约束
        NSLayoutConstraint.activate([
            targetLabelBackgroundImageView.topAnchor.constraint(equalTo: targetLabelContainer.topAnchor),
            targetLabelBackgroundImageView.leadingAnchor.constraint(equalTo: targetLabelContainer.leadingAnchor),
            targetLabelBackgroundImageView.trailingAnchor.constraint(equalTo: targetLabelContainer.trailingAnchor),
            targetLabelBackgroundImageView.bottomAnchor.constraint(equalTo: targetLabelContainer.bottomAnchor)
        ])
        
        targetTileImageView.contentMode = .scaleAspectFill
        targetTileImageView.clipsToBounds = true
        targetTileImageView.layer.cornerRadius = 4.2
        targetTileImageView.layer.borderWidth = 2
        targetTileImageView.layer.borderColor = UIColor.white.cgColor
        targetTileImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(targetTileImageView)
        
        // 倒计时标签
        countdownLabel.text = "5"
        countdownLabel.font = UIFont.systemFont(ofSize: isIPad ? 72 : 56, weight: .bold)
        countdownLabel.textColor = .systemRed
        countdownLabel.textAlignment = .center
        countdownLabel.translatesAutoresizingMaskIntoConstraints = false
        countdownLabel.layer.shadowColor = UIColor.black.cgColor
        countdownLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        countdownLabel.layer.shadowOpacity = 1.0
        countdownLabel.layer.shadowRadius = 8
        countdownLabel.alpha = 0
        view.addSubview(countdownLabel)
        
        let targetTileWidth: CGFloat = isIPad ? 120 : 80
        let targetTileHeight = targetTileWidth * 1.42
        
        let horizontalPadding: CGFloat = isIPad ? 20 : 16
        let verticalPadding: CGFloat = isIPad ? 10 : 8
        let targetLabelHeight: CGFloat = isIPad ? 44 : 36
        let targetLabelContainerWidth: CGFloat = isIPad ? 160 : 130
        let targetLabelContainerHeight: CGFloat = targetLabelHeight + verticalPadding * 2
        
        // 根据游戏模式设置Target标签和目标麻将的约束
        if gameSettings.gameMode == .vertical {
            // 垂直模式：Target标签在目标麻将上方，目标麻将距离屏幕右边缘45
            targetTileTrailingConstraint = targetTileImageView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -45)
            NSLayoutConstraint.activate([
                targetTileImageView.widthAnchor.constraint(equalToConstant: targetTileWidth),
                targetTileImageView.heightAnchor.constraint(equalToConstant: targetTileHeight),
                targetTileTrailingConstraint!,
                targetTileImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: isIPad ? -40 : -30),
                
                targetLabelContainer.centerXAnchor.constraint(equalTo: targetTileImageView.centerXAnchor),
                targetLabelContainer.bottomAnchor.constraint(equalTo: targetTileImageView.topAnchor, constant: isIPad ? -16 : -12),
                targetLabelContainer.widthAnchor.constraint(equalToConstant: targetLabelContainerWidth),
                targetLabelContainer.heightAnchor.constraint(equalToConstant: targetLabelContainerHeight),
                
                targetLabel.topAnchor.constraint(equalTo: targetLabelContainer.topAnchor, constant: verticalPadding),
                targetLabel.leadingAnchor.constraint(equalTo: targetLabelContainer.leadingAnchor, constant: horizontalPadding),
                targetLabel.trailingAnchor.constraint(equalTo: targetLabelContainer.trailingAnchor, constant: -horizontalPadding),
                targetLabel.bottomAnchor.constraint(equalTo: targetLabelContainer.bottomAnchor, constant: -verticalPadding),
                targetLabel.heightAnchor.constraint(equalToConstant: targetLabelHeight),
                
                countdownLabel.centerXAnchor.constraint(equalTo: targetTileImageView.centerXAnchor),
                countdownLabel.centerYAnchor.constraint(equalTo: targetTileImageView.centerYAnchor)
            ])
        } else {
            // 横向模式：Target标签在顶部，目标麻将在其下方，居中（整体向下移动40）
            if crosswiseCoordinator == nil {
                crosswiseCoordinator = CrosswiseArrangementCoordinator()
            }
            crosswiseCoordinator?.configureTargetIndicatorLayout(
                indicatorImageView: targetTileImageView,
                labelContainer: targetLabelContainer,
                label: targetLabel,
                backgroundImageView: targetLabelBackgroundImageView,
                countdownLabel: countdownLabel,
                in: view
            )
            targetTileCenterXConstraint = crosswiseCoordinator?.targetIndicatorCenterXConstraint
        }
    }
    
    private func setupScoreAndTimerLabels() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        scoreLabel.text = "Score: 0"
        scoreLabel.font = UIFont.systemFont(ofSize: isIPad ? 15 : 15, weight: .bold)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        scoreLabel.backgroundColor = .clear
        
        scoreLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        scoreLabelContainer.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        scoreLabelContainer.layer.cornerRadius = 10
        scoreLabelContainer.layer.masksToBounds = true
        scoreLabelContainer.addSubview(scoreLabel)
        view.addSubview(scoreLabelContainer)
        
        timerLabel.text = "Time: 0s"
        timerLabel.font = UIFont.systemFont(ofSize: isIPad ? 14 : 14, weight: .medium)
        timerLabel.textColor = .white
        timerLabel.textAlignment = .center
        timerLabel.translatesAutoresizingMaskIntoConstraints = false
        timerLabel.backgroundColor = .clear
        
        timerLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        timerLabelContainer.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        timerLabelContainer.layer.cornerRadius = 10
        timerLabelContainer.layer.masksToBounds = true
        timerLabelContainer.addSubview(timerLabel)
        view.addSubview(timerLabelContainer)
        
        let labelPadding: CGFloat = isIPad ? 16 : 12
        
        NSLayoutConstraint.activate([
            // 积分标签在右边
            scoreLabelContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: isIPad ? -30 : -20),
            scoreLabelContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 24 : 16),
            scoreLabelContainer.widthAnchor.constraint(greaterThanOrEqualToConstant: isIPad ? 120 : 100),
            
            scoreLabel.topAnchor.constraint(equalTo: scoreLabelContainer.topAnchor, constant: labelPadding / 2),
            scoreLabel.leadingAnchor.constraint(equalTo: scoreLabelContainer.leadingAnchor, constant: labelPadding),
            scoreLabel.trailingAnchor.constraint(equalTo: scoreLabelContainer.trailingAnchor, constant: -labelPadding),
            scoreLabel.bottomAnchor.constraint(equalTo: scoreLabelContainer.bottomAnchor, constant: -labelPadding / 2),
            scoreLabel.heightAnchor.constraint(equalToConstant: isIPad ? 40 : 32),
            
            // 计时标签和积分标签同一排，在积分标签左边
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
    
    private func setupMahjongTiles() {
        for container in mahjongTileContainers {
            container.removeFromSuperview()
        }
        
        mahjongTileImageViews.removeAll()
        mahjongTileContainers.removeAll()
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        
        let tileCount = gameSettings.tileCount
        
        if gameSettings.gameMode == .horizontal {
            // 横向模式
            if crosswiseCoordinator == nil {
                crosswiseCoordinator = CrosswiseArrangementCoordinator()
            }
            let (containers, imageViews) = crosswiseCoordinator!.arrangeTileElements(
                tileCount: tileCount,
                screenWidth: screenWidth,
                tapHandler: #selector(tileTapped(_:)),
                target: self,
                in: view
            )
            mahjongTileContainers = containers
            mahjongTileImageViews = imageViews
        } else {
            // 垂直模式：麻将竖着排列，适当增大尺寸
            let verticalPadding: CGFloat = isIPad ? 100 : 60
            let availableHeight = screenHeight - verticalPadding * 2
            let spacing: CGFloat = isIPad ? 40 : 30
            let maxTileHeight: CGFloat = isIPad ? 250 : 180
            let calculatedTileHeight = (availableHeight - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileHeight = min(calculatedTileHeight, maxTileHeight) / 1.3  // 增大尺寸（从除以2改为除以1.3）
            let tileWidth = tileHeight / 1.42
            
            let startY = (screenHeight - (tileHeight * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for i in 0..<tileCount {
                let containerView = UIView()
                containerView.translatesAutoresizingMaskIntoConstraints = false
                containerView.backgroundColor = .clear
                view.addSubview(containerView)
                
                let imageView = UIImageView()
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                imageView.layer.cornerRadius = 4.2
                imageView.isUserInteractionEnabled = true
                imageView.translatesAutoresizingMaskIntoConstraints = false
                
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tileTapped(_:)))
                imageView.addGestureRecognizer(tapGesture)
                imageView.tag = i
                
                containerView.addSubview(imageView)
                view.addSubview(containerView)
                
                mahjongTileImageViews.append(imageView)
                mahjongTileContainers.append(containerView)
                
                NSLayoutConstraint.activate([
                    containerView.widthAnchor.constraint(equalToConstant: tileWidth),
                    containerView.heightAnchor.constraint(equalToConstant: tileHeight),
                    containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: isIPad ? 60 : 40),  // 放在左边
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
        
        gameStarted = false
        tilesShown = false
        isAnimating = false
        
        mahjongTileImageNames = generateRandomTileNames()
        targetTileIndex = Int.random(in: 0..<gameSettings.tileCount)
        actualPositions = Array(0..<gameSettings.tileCount)
        
        for (index, imageView) in mahjongTileImageViews.enumerated() {
            imageView.image = UIImage(named: mahjongTileImageNames[index])
            imageView.alpha = 1.0
        }
        
        targetTileImageView.image = UIImage(named: mahjongTileImageNames[targetTileIndex])
        
        resetTilePositions()
        
        // 启动倒计时
        startCountdown()
    }
    
    private func startCountdown() {
        countdownValue = 5
        countdownLabel.text = "\(countdownValue)"
        countdownLabel.alpha = 1.0
        
        // 放大动画效果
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
                // 每次更新都有动画效果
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
            crosswiseCoordinator?.repositionTileElements(containers: mahjongTileContainers, screenWidth: screenWidth)
        } else {
            // 垂直模式：麻将放在左边，适当增大尺寸
            let verticalPadding: CGFloat = isIPad ? 100 : 60
            let availableHeight = screenHeight - verticalPadding * 2
            let spacing: CGFloat = isIPad ? 40 : 30
            let maxTileHeight: CGFloat = isIPad ? 250 : 180
            let calculatedTileHeight = (availableHeight - spacing * CGFloat(tileCount - 1)) / CGFloat(tileCount)
            let tileHeight = min(calculatedTileHeight, maxTileHeight) / 1.3  // 增大尺寸（从除以2改为除以1.3）
            let tileWidth = tileHeight / 1.42
            let startY = (screenHeight - (tileHeight * CGFloat(tileCount) + spacing * CGFloat(tileCount - 1))) / 2
            
            for (index, container) in mahjongTileContainers.enumerated() {
                let newCenterY = startY + tileHeight / 2 + CGFloat(index) * (tileHeight + spacing)
                container.center = CGPoint(x: isIPad ? 60 : 40 + tileWidth / 2, y: newCenterY)  // 放在左边
            }
        }
    }
    
    private func generateRandomTileNames() -> [String] {
        let tilePrefixes = ["ture"]
        var selectedNames: [String] = []
        var usedIndices = Set<Int>()
        
        while selectedNames.count < gameSettings.tileCount {
            let randomIndex = Int.random(in: 0...26)
            if !usedIndices.contains(randomIndex) {
                usedIndices.insert(randomIndex)
                let imageName = "\(tilePrefixes[0]) \(randomIndex)"
                selectedNames.append(imageName)
            }
        }
        
        return selectedNames
    }
    
    private func hideTilesAndStartShuffling() {
        tilesShown = false
        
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
                return
            }
            
            // 根据游戏模式选择交换方式
            if gameSettings.gameMode == .horizontal {
                // 横向模式：水平交换
                swapTilesRandomly()
            } else {
                // 垂直模式：垂直交换
                swapTilesRandomly()
            }
            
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
        let firstPos = positions[0]
        let secondPos = positions[1]
        
        swapTilePositions(from: firstPos, to: secondPos)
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
        guard let tappedImageView = gesture.view as? UIImageView else { return }
        
        let tappedIndex = tappedImageView.tag
        let correctPosition = actualPositions.firstIndex(of: targetTileIndex)
        
        if tappedIndex == correctPosition {
            handleCorrectAnswer()
        } else {
            handleWrongAnswer()
        }
    }
    
    private func handleCorrectAnswer() {
        currentScore += 10
        scoreLabel.text = "Score: \(currentScore)"
        roundsCompleted += 1
        correctAnswers += 1
        totalAttempts += 1
        
        let feedbackView = UIView()
        feedbackView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
        feedbackView.layer.cornerRadius = 12
        feedbackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(feedbackView)
        
        let feedbackLabel = UILabel()
        feedbackLabel.text = "Correct! +10"
        feedbackLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        feedbackLabel.textColor = .white
        feedbackLabel.textAlignment = .center
        feedbackLabel.translatesAutoresizingMaskIntoConstraints = false
        feedbackView.addSubview(feedbackLabel)
        
        NSLayoutConstraint.activate([
            feedbackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            feedbackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            feedbackView.widthAnchor.constraint(equalToConstant: 200),
            feedbackView.heightAnchor.constraint(equalToConstant: 80),
            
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
    
    private func handleWrongAnswer() {
        totalAttempts += 1
        currentScore = max(0, currentScore - 5) // 减5分，但分数不能为负
        scoreLabel.text = "Score: \(currentScore)"
        
        let feedbackView = UIView()
        feedbackView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.8)
        feedbackView.layer.cornerRadius = 12
        feedbackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(feedbackView)
        
        let feedbackLabel = UILabel()
        feedbackLabel.text = "Wrong! -5"
        feedbackLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        feedbackLabel.textColor = .white
        feedbackLabel.textAlignment = .center
        feedbackLabel.translatesAutoresizingMaskIntoConstraints = false
        feedbackView.addSubview(feedbackLabel)
        
        NSLayoutConstraint.activate([
            feedbackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            feedbackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            feedbackView.widthAnchor.constraint(equalToConstant: 200),
            feedbackView.heightAnchor.constraint(equalToConstant: 80),
            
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
    
    private func showResultAlert(isCorrect: Bool) {
        gameTimer?.invalidate()
        countdownTimer?.invalidate()
        
        let message = isCorrect ? "Correct! Well done!" : "Wrong answer. Try again!"
        let alert = UIAlertController(title: isCorrect ? "Success" : "Game Over", message: "\(message)\nFinal Score: \(currentScore)", preferredStyle: .alert)
        
        let playAgainAction = UIAlertAction(title: "Play Again", style: .default) { [weak self] _ in
            self?.resetGame()
        }
        
        let quitAction = UIAlertAction(title: "Quit", style: .cancel) { [weak self] _ in
            self?.dismiss(animated: true)
        }
        
        alert.addAction(playAgainAction)
        alert.addAction(quitAction)
        present(alert, animated: true)
    }
    
    private func resetGame() {
        currentScore = 0
        scoreLabel.text = "Score: 0"
        timerLabel.text = "Time: 0s"
        gameTimer?.invalidate()
        countdownTimer?.invalidate()
        gameStarted = false
        isAnimating = false
        tilesShown = false
        roundsCompleted = 0
        correctAnswers = 0
        totalAttempts = 0
        gameStartTime = nil
        countdownLabel.alpha = 0
        
        setupMahjongTiles()
        startNewRound()
    }
    
    private func startTimer() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.gameStartTime else { return }
            let elapsed = Int(Date().timeIntervalSince(startTime))
            self.timerLabel.text = "Time: \(elapsed)s"
        }
    }
    
    @objc private func backButtonTapped() {
        gameTimer?.invalidate()
        countdownTimer?.invalidate()
        dismiss(animated: true)
    }
    
}
