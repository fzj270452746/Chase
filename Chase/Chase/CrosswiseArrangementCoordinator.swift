//
//  CrosswiseArrangementCoordinator.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit

class CrosswiseArrangementCoordinator {
    
    weak var parentView: UIView?
    var targetIndicatorCenterXConstraint: NSLayoutConstraint?
    var tileContainers: [UIView] = []
    var tileImageViews: [UIImageView] = []
    
    private var deviceType: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }
    
    func configureTargetIndicatorLayout(
        indicatorImageView: UIImageView,
        labelContainer: UIView,
        label: UILabel,
        backgroundImageView: UIImageView,
        countdownLabel: UILabel,
        in parentView: UIView
    ) {
        self.parentView = parentView
        
        let indicatorWidth: CGFloat = deviceType ? 120 : 80
        let indicatorHeight = indicatorWidth * 1.42
        
        let sidePadding: CGFloat = deviceType ? 20 : 16
        let topBottomPadding: CGFloat = deviceType ? 10 : 8
        let labelHeight: CGFloat = deviceType ? 44 : 36
        let labelContainerWidth: CGFloat = deviceType ? 160 : 130
        let labelContainerHeight: CGFloat = labelHeight + topBottomPadding * 2
        
        targetIndicatorCenterXConstraint = indicatorImageView.centerXAnchor.constraint(equalTo: parentView.centerXAnchor)
        
        NSLayoutConstraint.activate([
            labelContainer.centerXAnchor.constraint(equalTo: parentView.centerXAnchor),
            labelContainer.topAnchor.constraint(equalTo: parentView.safeAreaLayoutGuide.topAnchor, constant: deviceType ? 100 : 100),
            labelContainer.widthAnchor.constraint(equalToConstant: labelContainerWidth),
            labelContainer.heightAnchor.constraint(equalToConstant: labelContainerHeight),
            
            label.topAnchor.constraint(equalTo: labelContainer.topAnchor, constant: topBottomPadding),
            label.leadingAnchor.constraint(equalTo: labelContainer.leadingAnchor, constant: sidePadding),
            label.trailingAnchor.constraint(equalTo: labelContainer.trailingAnchor, constant: -sidePadding),
            label.bottomAnchor.constraint(equalTo: labelContainer.bottomAnchor, constant: -topBottomPadding),
            label.heightAnchor.constraint(equalToConstant: labelHeight),
            
            indicatorImageView.topAnchor.constraint(equalTo: labelContainer.bottomAnchor, constant: deviceType ? 24 : 20),
            indicatorImageView.widthAnchor.constraint(equalToConstant: indicatorWidth),
            indicatorImageView.heightAnchor.constraint(equalToConstant: indicatorHeight),
            targetIndicatorCenterXConstraint!,
            
            countdownLabel.centerXAnchor.constraint(equalTo: indicatorImageView.centerXAnchor),
            countdownLabel.centerYAnchor.constraint(equalTo: indicatorImageView.centerYAnchor)
        ])
    }
    
    func arrangeTileElements(
        tileCount: Int,
        screenWidth: CGFloat,
        tapHandler: Selector,
        target: Any,
        in parentView: UIView
    ) -> ([UIView], [UIImageView]) {
        self.parentView = parentView
        
        tileContainers.removeAll()
        tileImageViews.removeAll()
        
        let sideMargin: CGFloat = deviceType ? 80 : 40
        let usableWidth = screenWidth - sideMargin * 2
        let gapSize: CGFloat = deviceType ? 50 : min(30, usableWidth * 0.08)
        let maxElementWidth: CGFloat = deviceType ? 200 : 150
        let computedElementWidth = (usableWidth - gapSize * CGFloat(tileCount - 1)) / CGFloat(tileCount)
        let elementWidth = min(computedElementWidth, maxElementWidth)
        let elementHeight = elementWidth * 1.42
        
        let initialX = (screenWidth - (elementWidth * CGFloat(tileCount) + gapSize * CGFloat(tileCount - 1))) / 2
        
        for index in 0..<tileCount {
            let wrapperView = UIView()
            wrapperView.translatesAutoresizingMaskIntoConstraints = false
            wrapperView.backgroundColor = .clear
            parentView.addSubview(wrapperView)
            
            let pictureView = UIImageView()
            pictureView.contentMode = .scaleAspectFill
            pictureView.clipsToBounds = true
            pictureView.layer.cornerRadius = 4.2
            pictureView.isUserInteractionEnabled = true
            pictureView.translatesAutoresizingMaskIntoConstraints = false
            
            let tapRecognizer = UITapGestureRecognizer(target: target, action: tapHandler)
            pictureView.addGestureRecognizer(tapRecognizer)
            pictureView.tag = index
            
            wrapperView.addSubview(pictureView)
            parentView.addSubview(wrapperView)
            
            tileImageViews.append(pictureView)
            tileContainers.append(wrapperView)
            
            NSLayoutConstraint.activate([
                wrapperView.widthAnchor.constraint(equalToConstant: elementWidth),
                wrapperView.heightAnchor.constraint(equalToConstant: elementHeight),
                wrapperView.leadingAnchor.constraint(equalTo: parentView.leadingAnchor, constant: initialX + CGFloat(index) * (elementWidth + gapSize)),
                wrapperView.centerYAnchor.constraint(equalTo: parentView.centerYAnchor, constant: deviceType ? 80 : 60),
                
                pictureView.topAnchor.constraint(equalTo: wrapperView.topAnchor),
                pictureView.leadingAnchor.constraint(equalTo: wrapperView.leadingAnchor),
                pictureView.trailingAnchor.constraint(equalTo: wrapperView.trailingAnchor),
                pictureView.bottomAnchor.constraint(equalTo: wrapperView.bottomAnchor)
            ])
        }
        
        return (tileContainers, tileImageViews)
    }
    
    func repositionTileElements(containers: [UIView], screenWidth: CGFloat) {
        guard let parentView = parentView else { return }
        
        let sideMargin: CGFloat = deviceType ? 80 : 40
        let usableWidth = screenWidth - sideMargin * 2
        let gapSize: CGFloat = deviceType ? 50 : min(30, usableWidth * 0.08)
        let maxElementWidth: CGFloat = deviceType ? 200 : 150
        let tileCount = containers.count
        let computedElementWidth = (usableWidth - gapSize * CGFloat(tileCount - 1)) / CGFloat(tileCount)
        let elementWidth = min(computedElementWidth, maxElementWidth)
        let initialX = (screenWidth - (elementWidth * CGFloat(tileCount) + gapSize * CGFloat(tileCount - 1))) / 2
        
        for (index, wrapperView) in containers.enumerated() {
            let newCenterX = initialX + elementWidth / 2 + CGFloat(index) * (elementWidth + gapSize)
            wrapperView.center = CGPoint(x: newCenterX, y: parentView.center.y + (deviceType ? 80 : 60))
        }
    }
}

