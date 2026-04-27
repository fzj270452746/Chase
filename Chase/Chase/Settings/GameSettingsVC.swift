//
//  GameSettingsVC.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit

enum GameMode: String {
    case horizontal = "Horizontal"
    case vertical = "Vertical"
}

enum GameSpeed: Int {
    case easy = 1
    case medium = 2
    case hard = 3
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
    
    var shuffleCount: Int {
        switch self {
        case .easy: return 3
        case .medium: return 5
        case .hard: return 7
        }
    }
    
    var shuffleSpeed: Double {
        switch self {
        case .easy: return 0.8
        case .medium: return 0.5
        case .hard: return 0.3
        }
    }
}

enum GameplayStyle: String, CaseIterable {
    case classic = "Classic"
    case judge = "Judge"
    case doubleTarget = "Double"
    case reverse = "Reverse"
    case match = "Match"
    
    var displayName: String {
        rawValue
    }
}

struct GameSettings {
    var tileCount: Int = 3
    var gameMode: GameMode = .horizontal
    var speed: GameSpeed = .medium
    var gameplayStyle: GameplayStyle = .classic
    
    init() {
        // 确保默认值在有效范围内
        self.tileCount = max(2, min(5, self.tileCount))
    }
}

class GameSettingsVC: UIViewController {
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    private let backButton = UIButton(type: .custom)
    private let titleLabel = UILabel()
    private let startButton = UIButton(type: .custom)
    
    // Tile Count
    private let tileCountLabel = UILabel()
    private let tileCountStepper = UIStepper()
    private let tileCountStepperContainer = UIView()
    private let tileCountValueLabel = UILabel()
    
    // Game Mode
    private let gameModeLabel = UILabel()
    private let gameModeSegmentedControl = UISegmentedControl(items: ["Horizontal", "Vertical"])
    
    // Gameplay Style
    private let gameplayStyleLabel = UILabel()
    private let gameplayStyleSegmentedControl = UISegmentedControl(items: GameplayStyle.allCases.map { $0.displayName })
    
    // Speed
    private let speedLabel = UILabel()
    private let speedSegmentedControl = UISegmentedControl(items: ["Easy", "Medium", "Hard"])
    
    var settings = GameSettings()
    var onStartGame: ((GameSettings) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupBackButton()
        setupTitleLabel()
        setupTileCountControls()
        setupGameModeControls()
        setupGameplayStyleControls()
        setupSpeedControls()
        setupStartButton()
        setupConstraints()
        updateDisplay()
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
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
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
        titleLabel.text = "Game Settings"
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
    }
    
    private func setupTileCountControls() {
        tileCountLabel.text = "Tile Count:"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        tileCountLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .semibold)
        tileCountLabel.textColor = .white
        tileCountLabel.translatesAutoresizingMaskIntoConstraints = false
        tileCountLabel.layer.shadowColor = UIColor.black.cgColor
        tileCountLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        tileCountLabel.layer.shadowOpacity = 0.8
        tileCountLabel.layer.shadowRadius = 3
        view.addSubview(tileCountLabel)
        
        // 设置stepper容器背景
        tileCountStepperContainer.backgroundColor = UIColor(red: 0.3, green: 0.25, blue: 0.65, alpha: 0.85)
        tileCountStepperContainer.layer.cornerRadius = 12
        tileCountStepperContainer.layer.shadowColor = UIColor.black.cgColor
        tileCountStepperContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        tileCountStepperContainer.layer.shadowOpacity = 0.3
        tileCountStepperContainer.layer.shadowRadius = 4
        tileCountStepperContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tileCountStepperContainer)
        
        // 设置stepper
        tileCountStepper.minimumValue = 2
        tileCountStepper.maximumValue = 5
        tileCountStepper.value = Double(settings.tileCount)
        tileCountStepper.stepValue = 1
        tileCountStepper.tintColor = .white
        tileCountStepper.translatesAutoresizingMaskIntoConstraints = false
        tileCountStepper.addTarget(self, action: #selector(tileCountChanged), for: .valueChanged)
        tileCountStepperContainer.addSubview(tileCountStepper)
        
        tileCountValueLabel.text = "\(settings.tileCount)"
        tileCountValueLabel.font = UIFont.systemFont(ofSize: isIPad ? 22 : 18, weight: .bold)
        tileCountValueLabel.textColor = .white
        tileCountValueLabel.textAlignment = .center
        tileCountValueLabel.translatesAutoresizingMaskIntoConstraints = false
        tileCountValueLabel.layer.shadowColor = UIColor.black.cgColor
        tileCountValueLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        tileCountValueLabel.layer.shadowOpacity = 0.8
        tileCountValueLabel.layer.shadowRadius = 3
        view.addSubview(tileCountValueLabel)
    }
    
    private func setupGameModeControls() {
        gameModeLabel.text = "Game Mode:"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        gameModeLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .semibold)
        gameModeLabel.textColor = .white
        gameModeLabel.translatesAutoresizingMaskIntoConstraints = false
        gameModeLabel.layer.shadowColor = UIColor.black.cgColor
        gameModeLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        gameModeLabel.layer.shadowOpacity = 0.8
        gameModeLabel.layer.shadowRadius = 3
        view.addSubview(gameModeLabel)
        
        // 美化分段控制器
        gameModeSegmentedControl.selectedSegmentIndex = 0
        gameModeSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        gameModeSegmentedControl.addTarget(self, action: #selector(gameModeChanged), for: .valueChanged)
        
        // 设置分段控制器的样式
        let selectedColor = UIColor(red: 0.3, green: 0.25, blue: 0.65, alpha: 0.85)
        if #available(iOS 13.0, *) {
            gameModeSegmentedControl.selectedSegmentTintColor = selectedColor
        } else {
            gameModeSegmentedControl.tintColor = selectedColor
        }
        gameModeSegmentedControl.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        gameModeSegmentedControl.layer.cornerRadius = 8
        gameModeSegmentedControl.layer.borderWidth = 2
        gameModeSegmentedControl.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        
        // 设置文字颜色
        gameModeSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 18 : 16, weight: .semibold)
        ], for: .normal)
        gameModeSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 18 : 16, weight: .bold)
        ], for: .selected)
        
        view.addSubview(gameModeSegmentedControl)
    }
    
    private func setupSpeedControls() {
        speedLabel.text = "Speed:"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        speedLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .semibold)
        speedLabel.textColor = .white
        speedLabel.translatesAutoresizingMaskIntoConstraints = false
        speedLabel.layer.shadowColor = UIColor.black.cgColor
        speedLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        speedLabel.layer.shadowOpacity = 0.8
        speedLabel.layer.shadowRadius = 3
        view.addSubview(speedLabel)
        
        // 美化分段控制器
        speedSegmentedControl.selectedSegmentIndex = 1
        speedSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        speedSegmentedControl.addTarget(self, action: #selector(speedChanged), for: .valueChanged)
        
        // 设置分段控制器的样式
        let selectedColor = UIColor(red: 0.3, green: 0.25, blue: 0.65, alpha: 0.85)
        if #available(iOS 13.0, *) {
            speedSegmentedControl.selectedSegmentTintColor = selectedColor
        } else {
            speedSegmentedControl.tintColor = selectedColor
        }
        speedSegmentedControl.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        speedSegmentedControl.layer.cornerRadius = 8
        speedSegmentedControl.layer.borderWidth = 2
        speedSegmentedControl.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        
        // 设置文字颜色
        speedSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 18 : 16, weight: .semibold)
        ], for: .normal)
        speedSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 18 : 16, weight: .bold)
        ], for: .selected)
        
        view.addSubview(speedSegmentedControl)
    }

    private func setupGameplayStyleControls() {
        gameplayStyleLabel.text = "Play Style:"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        gameplayStyleLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .semibold)
        gameplayStyleLabel.textColor = .white
        gameplayStyleLabel.translatesAutoresizingMaskIntoConstraints = false
        gameplayStyleLabel.layer.shadowColor = UIColor.black.cgColor
        gameplayStyleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        gameplayStyleLabel.layer.shadowOpacity = 0.8
        gameplayStyleLabel.layer.shadowRadius = 3
        view.addSubview(gameplayStyleLabel)
        
        gameplayStyleSegmentedControl.selectedSegmentIndex = 0
        gameplayStyleSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        gameplayStyleSegmentedControl.addTarget(self, action: #selector(gameplayStyleChanged), for: .valueChanged)
        
        let selectedColor = UIColor(red: 0.3, green: 0.25, blue: 0.65, alpha: 0.85)
        if #available(iOS 13.0, *) {
            gameplayStyleSegmentedControl.selectedSegmentTintColor = selectedColor
        } else {
            gameplayStyleSegmentedControl.tintColor = selectedColor
        }
        gameplayStyleSegmentedControl.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        gameplayStyleSegmentedControl.layer.cornerRadius = 8
        gameplayStyleSegmentedControl.layer.borderWidth = 2
        gameplayStyleSegmentedControl.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        
        gameplayStyleSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 16 : 12, weight: .semibold)
        ], for: .normal)
        gameplayStyleSegmentedControl.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: isIPad ? 16 : 12, weight: .bold)
        ], for: .selected)
        
        view.addSubview(gameplayStyleSegmentedControl)
    }
    
    private func setupStartButton() {
        startButton.setTitle("Start Game", for: .normal)
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        startButton.titleLabel?.font = UIFont.systemFont(ofSize: isIPad ? 28 : 24, weight: .semibold)
        startButton.setBackgroundImage(UIImage(named: "button2"), for: .normal)
        startButton.setTitleColor(.white, for: .normal)
        startButton.imageView?.contentMode = .scaleToFill
        startButton.layer.shadowColor = UIColor.black.cgColor
        startButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        startButton.layer.shadowOpacity = 0.5
        startButton.layer.shadowRadius = 8
        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.addTarget(self, action: #selector(startButtonTapped), for: .touchUpInside)
        
        // 添加按钮按下和释放的动画效果
        startButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        startButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside])
        
        view.addSubview(startButton)
    }
    
    private func setupConstraints() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let spacing: CGFloat = isIPad ? 40 : 30
        let controlSpacing: CGFloat = isIPad ? 24 : 20
        let buttonWidth: CGFloat = isIPad ? 300 : 220
        let buttonHeight: CGFloat = isIPad ? 70 : 60
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isIPad ? 40 : 30),
            
            tileCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tileCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: spacing),
            
            tileCountValueLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tileCountValueLabel.topAnchor.constraint(equalTo: tileCountLabel.bottomAnchor, constant: 12),
            
            tileCountStepperContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tileCountStepperContainer.topAnchor.constraint(equalTo: tileCountValueLabel.bottomAnchor, constant: 12),
            tileCountStepperContainer.widthAnchor.constraint(equalToConstant: isIPad ? 140 : 120),
            tileCountStepperContainer.heightAnchor.constraint(equalToConstant: isIPad ? 50 : 44),
            
            tileCountStepper.centerXAnchor.constraint(equalTo: tileCountStepperContainer.centerXAnchor),
            tileCountStepper.centerYAnchor.constraint(equalTo: tileCountStepperContainer.centerYAnchor),
            
            gameModeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameModeLabel.topAnchor.constraint(equalTo: tileCountStepperContainer.bottomAnchor, constant: spacing),
            
            gameModeSegmentedControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameModeSegmentedControl.topAnchor.constraint(equalTo: gameModeLabel.bottomAnchor, constant: controlSpacing),
            gameModeSegmentedControl.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            gameModeSegmentedControl.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            
            gameplayStyleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameplayStyleLabel.topAnchor.constraint(equalTo: gameModeSegmentedControl.bottomAnchor, constant: spacing),
            
            gameplayStyleSegmentedControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameplayStyleSegmentedControl.topAnchor.constraint(equalTo: gameplayStyleLabel.bottomAnchor, constant: controlSpacing),
            gameplayStyleSegmentedControl.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            gameplayStyleSegmentedControl.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            speedLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            speedLabel.topAnchor.constraint(equalTo: gameplayStyleSegmentedControl.bottomAnchor, constant: spacing),
            
            speedSegmentedControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            speedSegmentedControl.topAnchor.constraint(equalTo: speedLabel.bottomAnchor, constant: controlSpacing),
            speedSegmentedControl.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            speedSegmentedControl.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.topAnchor.constraint(equalTo: speedSegmentedControl.bottomAnchor, constant: spacing * 1.5),
            startButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            startButton.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
    }
    
    private func updateDisplay() {
        tileCountValueLabel.text = "\(settings.tileCount)"
        tileCountStepper.value = Double(settings.tileCount)
        
        gameModeSegmentedControl.selectedSegmentIndex = settings.gameMode == .horizontal ? 0 : 1
        gameplayStyleSegmentedControl.selectedSegmentIndex = GameplayStyle.allCases.firstIndex(of: settings.gameplayStyle) ?? 0
        
        switch settings.speed {
        case .easy:
            speedSegmentedControl.selectedSegmentIndex = 0
        case .medium:
            speedSegmentedControl.selectedSegmentIndex = 1
        case .hard:
            speedSegmentedControl.selectedSegmentIndex = 2
        }
    }
    
    @objc private func tileCountChanged() {
        settings.tileCount = Int(tileCountStepper.value)
        tileCountValueLabel.text = "\(settings.tileCount)"
    }
    
    @objc private func gameModeChanged() {
        settings.gameMode = gameModeSegmentedControl.selectedSegmentIndex == 0 ? .horizontal : .vertical
    }
    
    @objc private func speedChanged() {
        switch speedSegmentedControl.selectedSegmentIndex {
        case 0:
            settings.speed = .easy
        case 1:
            settings.speed = .medium
        case 2:
            settings.speed = .hard
        default:
            settings.speed = .medium
        }
    }
    
    @objc private func gameplayStyleChanged() {
        let selectedIndex = gameplayStyleSegmentedControl.selectedSegmentIndex
        settings.gameplayStyle = GameplayStyle.allCases[selectedIndex]
    }
    
    @objc private func startButtonTapped() {
        // 先关闭设置页面，然后在完成回调中启动游戏
        dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            self.onStartGame?(self.settings)
        }
    }
    
    @objc private func backButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func buttonTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }
    
    @objc private func buttonTouchUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
        }
    }
    
}
