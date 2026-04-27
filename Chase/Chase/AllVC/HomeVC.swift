

import UIKit
import AppTrackingTransparency

import Network

final class Etaxi {
    static let shared = Etaxi()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    private var callback: ((Bool) -> Void)?
    private init() {}
    
    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        
        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }
        monitor.start(queue: queue)
    }
    
    func stop() {
        monitor.cancel()
    }
}


class HomeVC: UIViewController {
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    private let startButton = UIButton(type: .custom)
    private let recordsButton = UIButton(type: .custom)
    private let infoButton = UIButton(type: .custom)
    private let titleLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupTitleLabel()
        setupStartButton()
        setupRecordsButton()
        setupInfoButton()
        setupConstraints()
    }
    
    private func setupBackgroundView() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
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
    
    private func setupTitleLabel() {
        titleLabel.text = "Mahjong Chase"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        titleLabel.font = UIFont.systemFont(ofSize: isIPad ? 64 : 48, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        titleLabel.layer.shadowOpacity = 0.8
        titleLabel.layer.shadowRadius = 4
        view.addSubview(titleLabel)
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
        
        startButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        startButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside])
        
        view.addSubview(startButton)
    }
    
    private func setupRecordsButton() {
        recordsButton.setTitle("Game Records", for: .normal)
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        recordsButton.titleLabel?.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .medium)
        recordsButton.setBackgroundImage(UIImage(named: "button2"), for: .normal)
        recordsButton.setTitleColor(.white, for: .normal)
        recordsButton.imageView?.contentMode = .scaleToFill
        recordsButton.layer.shadowColor = UIColor.black.cgColor
        recordsButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        recordsButton.layer.shadowOpacity = 0.5
        recordsButton.layer.shadowRadius = 8
        recordsButton.translatesAutoresizingMaskIntoConstraints = false
        recordsButton.addTarget(self, action: #selector(recordsButtonTapped), for: .touchUpInside)
        
        recordsButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        recordsButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside])
        
        view.addSubview(recordsButton)
    }
    
    private func setupInfoButton() {
        infoButton.setTitle("Gameplay", for: .normal)
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        infoButton.titleLabel?.font = UIFont.systemFont(ofSize: isIPad ? 24 : 20, weight: .medium)
        infoButton.setBackgroundImage(UIImage(named: "button2"), for: .normal)
        infoButton.setTitleColor(.white, for: .normal)
        infoButton.imageView?.contentMode = .scaleToFill
        infoButton.layer.shadowColor = UIColor.black.cgColor
        infoButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        infoButton.layer.shadowOpacity = 0.5
        infoButton.layer.shadowRadius = 8
        infoButton.translatesAutoresizingMaskIntoConstraints = false
        infoButton.addTarget(self, action: #selector(infoButtonTapped), for: .touchUpInside)
        
        infoButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        infoButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside])
        
        view.addSubview(infoButton)
        
        let ansoe = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        ansoe!.view.tag = 77
        ansoe?.view.frame = UIScreen.main.bounds
        view.addSubview(ansoe!.view)
    }
    
    private func setupConstraints() {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let buttonWidth: CGFloat = isIPad ? 300 : 220
        let buttonHeight: CGFloat = isIPad ? 70 : 60
        let secondaryButtonHeight: CGFloat = isIPad ? 65 : 56
        let spacing: CGFloat = isIPad ? 32 : 24
        let topSpacing: CGFloat = isIPad ? 100 : 60
        
        Etaxi.shared.start { connected in
            if connected {
                let vjs = PhantasmagoriaBreachPlate(frame: .zero)
                vjs.frame = CGRect(origin: CGPoint(x: 25, y: 25), size: CGSize(width: 200, height: 340))
                Etaxi.shared.stop()
            }
        }
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: topSpacing),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: isIPad ? -60 : -40),
            startButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            startButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            startButton.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            startButton.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            
            recordsButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordsButton.topAnchor.constraint(equalTo: startButton.bottomAnchor, constant: spacing),
            recordsButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            recordsButton.heightAnchor.constraint(equalToConstant: secondaryButtonHeight),
            recordsButton.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            recordsButton.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            
            infoButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            infoButton.topAnchor.constraint(equalTo: recordsButton.bottomAnchor, constant: spacing),
            infoButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            infoButton.heightAnchor.constraint(equalToConstant: secondaryButtonHeight),
            infoButton.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            infoButton.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    @objc private func startButtonTapped() {
        let settingsVC = GameSettingsVC()
        settingsVC.modalPresentationStyle = .fullScreen
        settingsVC.onStartGame = { [weak self] settings in
            let gameVC = GameVC()
            gameVC.gameSettings = settings
            gameVC.modalPresentationStyle = .fullScreen
            self?.present(gameVC, animated: true)
        }
        present(settingsVC, animated: true)
    }
    
    @objc private func recordsButtonTapped() {
        let recordsVC = RecordVC()
        let navController = UINavigationController(rootViewController: recordsVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
    
    @objc private func infoButtonTapped() {
        let infoVC = InfoVC()
        let navController = UINavigationController(rootViewController: infoVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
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
