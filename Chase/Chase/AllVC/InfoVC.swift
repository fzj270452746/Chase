//
//  InfoVC.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit

class InfoVC: UIViewController {
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    private let backButton = UIButton(type: .custom)
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let descriptionTextView = UITextView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundView()
        setupOverlayView()
        setupBackButton()
        setupScrollView()
        setupTitleLabel()
        setupDescriptionTextView()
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
    
    private func setupScrollView() {
        scrollView.backgroundColor = .clear
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        view.addSubview(scrollView)
        
        contentView.backgroundColor = .clear
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let topOffset: CGFloat = isIPad ? 100 : 80
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: topOffset),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupTitleLabel() {
        titleLabel.text = "Gameplay"
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        titleLabel.font = UIFont.systemFont(ofSize: isIPad ? 42 : 32, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        titleLabel.layer.shadowOpacity = 0.8
        titleLabel.layer.shadowRadius = 4
        contentView.addSubview(titleLabel)
        
        let horizontalPadding: CGFloat = isIPad ? 60 : 20
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalPadding),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -horizontalPadding)
        ])
    }
    
    private func setupDescriptionTextView() {
        let gameDescription = """
        
        Gameplay
        
        1. Watch the target tile shown at the top for 5 seconds.
        
        2. After tiles flip, they will shuffle positions.
        
        3. Complete the task based on the selected Play Style.
        
        Play Styles
        
        • Classic: Tap the tile matching the target.
        • Judge: After shuffling, answer whether the shown tile is still the original target.
        • Double: Remember 2 targets and tap them in order.
        • Reverse: Avoid the shown target and tap any other tile.
        • Match: Tap a tile from the same color / type group as the target.
        
        Scoring
        
        • Correct: +10 points
        • Wrong: -5 points
        • Double mode final correct sequence: +15 points
        
        Tips: Focus during the countdown and track the shuffling!
        """
        
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        
        descriptionTextView.text = gameDescription
        descriptionTextView.font = UIFont.systemFont(ofSize: isIPad ? 22 : 17, weight: .regular)
        descriptionTextView.textColor = .white
        descriptionTextView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        descriptionTextView.layer.cornerRadius = isIPad ? 20 : 16
        descriptionTextView.isEditable = false
        descriptionTextView.isScrollEnabled = false
        let textInset: CGFloat = isIPad ? 30 : 20
        descriptionTextView.textContainerInset = UIEdgeInsets(top: textInset, left: textInset, bottom: textInset, right: textInset)
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(descriptionTextView)
        
        let horizontalPadding: CGFloat = isIPad ? 60 : 20
        NSLayoutConstraint.activate([
            descriptionTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: isIPad ? 40 : 30),
            descriptionTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalPadding),
            descriptionTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -horizontalPadding),
            descriptionTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    @objc private func backButtonTapped() {
        dismiss(animated: true)
    }
    
}
