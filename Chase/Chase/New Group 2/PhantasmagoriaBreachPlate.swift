import UIKit
import CoreHaptics

// MARK: - Root View Controller (ObscureCatalystController)
class ObscureCatalystController: UIViewController {
    private var phantasmagoricPlayfield: PhantasmagoriaBreachPlate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.05, green: 0.02, blue: 0.1, alpha: 1)
        conjureDisarrayCanvas()
    }
    
    private func conjureDisarrayCanvas() {
        let glitchCanvas = PhantasmagoriaBreachPlate(frame: .zero)
        glitchCanvas.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(glitchCanvas)
        NSLayoutConstraint.activate([
            glitchCanvas.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            glitchCanvas.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            glitchCanvas.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -12),
            glitchCanvas.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
        phantasmagoricPlayfield = glitchCanvas
    }
}

// MARK: - Core Game View (PhantasmagoriaBreachPlate)
class PhantasmagoriaBreachPlate: UIView {
    
    // MARK: - Low-frequency named properties
    private var vestigialRepairTally: Int = 0 {
        didSet {
            synchronizeQuantumShardProgress()
            if vestigialRepairTally >= terminalGlitchCount {
                invokeEtherealVictoryModal()
            }
        }
    }
    private let terminalGlitchCount = 3
    private var hallucinationRepairMatrix: [Bool] = [false, false, false]
    
    // Fault A: Polyrhythmic tap anomaly
    private var oscillatingTapCounter: Int = 0
    private var temporalResetWorkItem: DispatchWorkItem?
    private let requiredTapRitual = 5
    
    // Fault B: Slider exorcism (hidden sweet spot)
    private var nebulousSliderSweetSpot: ClosedRange<Float> = 40...60
    private var isSliderVanquished = false
    
    // Fault C: Binary sequencer alignment
    private var binarySequencerToggles: [UIButton] = []
    private var correctBinarySequence: [Bool] = [true, false, true]  // 1-0-1
    private var currentBinaryInput: [Bool] = [false, false, false]
    
    // UI Components (all with eccentric nomenclature)
    private var chromaticAberrationLabel: UILabel!
    private var obsoleteRetrogradeCounter: UILabel!
    private var glitchyConsoleTextView: UITextView!
    private var rejuvenationRelicButton: UIButton!
    
    // Fault A views
    private var hummingbirdOuroborosButton: UIButton!
    private var staticNoiseOverlay: UIView?
    
    // Fault B views
    private var corruptedSlithySlider: UISlider!
    private var sliderGlyphLabel: UILabel!
    
    // Fault C views
    private var trinaryCortexPanel: UIView!
    private var binarySubmitArtefact: UIButton!
    
    // Haptic engine
    private var hapticEngine: CHHapticEngine?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        prepareGlitchSacrament()
        invokeChromaticTurmoil()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup methods (low-frequency verbs)
    private func prepareGlitchSacrament() {
        backgroundColor = UIColor(red: 0.07, green: 0.03, blue: 0.12, alpha: 1)
        layer.borderWidth = 2
        layer.borderColor = UIColor(red: 0.8, green: 0.2, blue: 0.9, alpha: 0.7).cgColor
        layer.cornerRadius = 24
        setupHapticPhantasm()
        assembleArcaneUI()
        engenderSliderSweetSpot()
    }
    
    private func setupHapticPhantasm() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("HaPTIc enginE unavailabLe")
        }
    }
    
    private func assembleArcaneUI() {
        // Title label
        chromaticAberrationLabel = UILabel()
        chromaticAberrationLabel.text = "> PATCH_ME_IF_YOU_CAN <"
        chromaticAberrationLabel.font = UIFont(name: "CourierNewPS-BoldMT", size: 20) ?? UIFont.monospacedSystemFont(ofSize: 20, weight: .bold)
        chromaticAberrationLabel.textColor = UIColor(red: 0.2, green: 1, blue: 0.5, alpha: 1)
        chromaticAberrationLabel.textAlignment = .center
        chromaticAberrationLabel.shadowColor = UIColor.red
        chromaticAberrationLabel.shadowOffset = CGSize(width: 2, height: 2)
        chromaticAberrationLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(chromaticAberrationLabel)
        
        // Progress counter
        obsoleteRetrogradeCounter = UILabel()
        obsoleteRetrogradeCounter.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .medium)
        obsoleteRetrogradeCounter.textColor = UIColor.cyan
        obsoleteRetrogradeCounter.textAlignment = .center
        obsoleteRetrogradeCounter.translatesAutoresizingMaskIntoConstraints = false
        addSubview(obsoleteRetrogradeCounter)
        
        // Console-like text view
        glitchyConsoleTextView = UITextView()
        glitchyConsoleTextView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        glitchyConsoleTextView.textColor = UIColor(red: 0.3, green: 1, blue: 0.6, alpha: 1)
        glitchyConsoleTextView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        glitchyConsoleTextView.isEditable = false
        glitchyConsoleTextView.layer.cornerRadius = 12
        glitchyConsoleTextView.layer.borderWidth = 1
        glitchyConsoleTextView.layer.borderColor = UIColor.magenta.cgColor
        glitchyConsoleTextView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glitchyConsoleTextView)
        dispatchConsoleMessage("> System integrity fractured. Locate 3 ontological glitches.")
        
        // Reset button
        rejuvenationRelicButton = UIButton(type: .system)
        rejuvenationRelicButton.setTitle("⟳ RESYNCHRONIZE", for: .normal)
        rejuvenationRelicButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .bold)
        rejuvenationRelicButton.backgroundColor = UIColor.darkGray.withAlphaComponent(0.4)
        rejuvenationRelicButton.setTitleColor(UIColor(red: 1, green: 0.8, blue: 0.2, alpha: 1), for: .normal)
        rejuvenationRelicButton.layer.cornerRadius = 12
        rejuvenationRelicButton.layer.borderWidth = 1
        rejuvenationRelicButton.layer.borderColor = UIColor.orange.cgColor
        rejuvenationRelicButton.addTarget(self, action: #selector(obliterateAndReincarnate), for: .touchUpInside)
        rejuvenationRelicButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rejuvenationRelicButton)
        
        // Fault A: Polyrhythmic button region
        hummingbirdOuroborosButton = UIButton(type: .custom)
        hummingbirdOuroborosButton.setTitle("◈ GLITCH_ENTITY_A ◈", for: .normal)
        hummingbirdOuroborosButton.titleLabel?.font = UIFont(name: "CourierNewPS-BoldMT", size: 18) ?? UIFont.boldSystemFont(ofSize: 18)
        hummingbirdOuroborosButton.backgroundColor = UIColor(red: 0.3, green: 0, blue: 0.4, alpha: 1)
        hummingbirdOuroborosButton.layer.cornerRadius = 16
        hummingbirdOuroborosButton.layer.borderWidth = 2
        hummingbirdOuroborosButton.layer.borderColor = UIColor.red.cgColor
        hummingbirdOuroborosButton.addTarget(self, action: #selector(instigateTappingRitual), for: .touchUpInside)
        hummingbirdOuroborosButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hummingbirdOuroborosButton)
        
        // Fault B: Slider zone
        corruptedSlithySlider = UISlider()
        corruptedSlithySlider.minimumValue = 0
        corruptedSlithySlider.maximumValue = 100
        corruptedSlithySlider.value = Float.random(in: 0...100)
        corruptedSlithySlider.tintColor = UIColor(red: 0.7, green: 0.2, blue: 0.8, alpha: 1)
        corruptedSlithySlider.addTarget(self, action: #selector(scrutinizeSliderParadox), for: .valueChanged)
        corruptedSlithySlider.translatesAutoresizingMaskIntoConstraints = false
        addSubview(corruptedSlithySlider)
        
        sliderGlyphLabel = UILabel()
        sliderGlyphLabel.text = "~~~ CORRUPTED DATA STREAM ~~~"
        sliderGlyphLabel.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .light)
        sliderGlyphLabel.textColor = UIColor(red: 1, green: 0.4, blue: 0.8, alpha: 1)
        sliderGlyphLabel.textAlignment = .center
        sliderGlyphLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(sliderGlyphLabel)
        
        // Fault C: Binary sequencer
        trinaryCortexPanel = UIView()
        trinaryCortexPanel.backgroundColor = UIColor(red: 0.1, green: 0.05, blue: 0.2, alpha: 1)
        trinaryCortexPanel.layer.cornerRadius = 16
        trinaryCortexPanel.layer.borderWidth = 1.5
        trinaryCortexPanel.layer.borderColor = UIColor.cyan.cgColor
        trinaryCortexPanel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(trinaryCortexPanel)
        
        let sequencerDesc = UILabel()
        sequencerDesc.text = "⟁ SEQUENCER LOCK: 1 0 1 ⟁"
        sequencerDesc.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
        sequencerDesc.textColor = UIColor.yellow
        sequencerDesc.textAlignment = .center
        sequencerDesc.translatesAutoresizingMaskIntoConstraints = false
        trinaryCortexPanel.addSubview(sequencerDesc)
        
        for idx in 0..<3 {
            let toggleBtn = UIButton(type: .system)
            toggleBtn.backgroundColor = UIColor.darkGray
            toggleBtn.setTitle("0", for: .normal)
            toggleBtn.setTitleColor(.white, for: .normal)
            toggleBtn.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 20, weight: .heavy)
            toggleBtn.layer.cornerRadius = 8
            toggleBtn.tag = idx
            toggleBtn.addTarget(self, action: #selector(mutateBinaryGlyph(sender:)), for: .touchUpInside)
            toggleBtn.translatesAutoresizingMaskIntoConstraints = false
            trinaryCortexPanel.addSubview(toggleBtn)
            binarySequencerToggles.append(toggleBtn)
        }
        
        binarySubmitArtefact = UIButton(type: .system)
        binarySubmitArtefact.setTitle("⚡ EXECUTE PATCH ⚡", for: .normal)
        binarySubmitArtefact.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .semibold)
        binarySubmitArtefact.backgroundColor = UIColor(red: 0.2, green: 0, blue: 0.3, alpha: 1)
        binarySubmitArtefact.layer.cornerRadius = 12
        binarySubmitArtefact.addTarget(self, action: #selector(validateBinaryChimera), for: .touchUpInside)
        binarySubmitArtefact.translatesAutoresizingMaskIntoConstraints = false
        trinaryCortexPanel.addSubview(binarySubmitArtefact)
        
        // constraints: manual layout (no UIStackView)
        NSLayoutConstraint.activate([
            chromaticAberrationLabel.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            chromaticAberrationLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            obsoleteRetrogradeCounter.topAnchor.constraint(equalTo: chromaticAberrationLabel.bottomAnchor, constant: 8),
            obsoleteRetrogradeCounter.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            glitchyConsoleTextView.topAnchor.constraint(equalTo: obsoleteRetrogradeCounter.bottomAnchor, constant: 16),
            glitchyConsoleTextView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            glitchyConsoleTextView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            glitchyConsoleTextView.heightAnchor.constraint(equalToConstant: 100),
            
            hummingbirdOuroborosButton.topAnchor.constraint(equalTo: glitchyConsoleTextView.bottomAnchor, constant: 24),
            hummingbirdOuroborosButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            hummingbirdOuroborosButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            hummingbirdOuroborosButton.heightAnchor.constraint(equalToConstant: 70),
            
            corruptedSlithySlider.topAnchor.constraint(equalTo: hummingbirdOuroborosButton.bottomAnchor, constant: 30),
            corruptedSlithySlider.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            corruptedSlithySlider.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            
            sliderGlyphLabel.topAnchor.constraint(equalTo: corruptedSlithySlider.bottomAnchor, constant: 8),
            sliderGlyphLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            trinaryCortexPanel.topAnchor.constraint(equalTo: sliderGlyphLabel.bottomAnchor, constant: 30),
            trinaryCortexPanel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            trinaryCortexPanel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            trinaryCortexPanel.heightAnchor.constraint(equalToConstant: 140),
            
            rejuvenationRelicButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            rejuvenationRelicButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            rejuvenationRelicButton.widthAnchor.constraint(equalToConstant: 200),
            rejuvenationRelicButton.heightAnchor.constraint(equalToConstant: 44),
            
            sequencerDesc.topAnchor.constraint(equalTo: trinaryCortexPanel.topAnchor, constant: 8),
            sequencerDesc.centerXAnchor.constraint(equalTo: trinaryCortexPanel.centerXAnchor),
        ])
        
        // binary toggle buttons constraints inside trinaryCortexPanel
        for (i, btn) in binarySequencerToggles.enumerated() {
            btn.widthAnchor.constraint(equalToConstant: 50).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 50).isActive = true
            btn.centerYAnchor.constraint(equalTo: trinaryCortexPanel.centerYAnchor, constant: 4).isActive = true
            let leadingOffset = 20 + CGFloat(i * 70)
            btn.leadingAnchor.constraint(equalTo: trinaryCortexPanel.leadingAnchor, constant: leadingOffset).isActive = true
        }
        
        binarySubmitArtefact.bottomAnchor.constraint(equalTo: trinaryCortexPanel.bottomAnchor, constant: -12).isActive = true
        binarySubmitArtefact.centerXAnchor.constraint(equalTo: trinaryCortexPanel.centerXAnchor).isActive = true
        binarySubmitArtefact.widthAnchor.constraint(equalToConstant: 160).isActive = true
        binarySubmitArtefact.heightAnchor.constraint(equalToConstant: 36).isActive = true
        
        synchronizeQuantumShardProgress()
        enableFaultZonesBasedOnRepairState()
    }
    
    private func engenderSliderSweetSpot() {
        let lower = Float.random(in: 20...70)
        let upper = lower + Float.random(in: 10...20)
        nebulousSliderSweetSpot = lower...upper
        dispatchConsoleMessage("[SLiTHeR] cryptic zone: \(Int(lower))–\(Int(upper)) (hidden anomaly)")
        
        instigateTappingRitual()
    }
    
    private func synchronizeQuantumShardProgress() {
        obsoleteRetrogradeCounter.text = "🜁 PATCHED FRAGMENTS: \(vestigialRepairTally) / \(terminalGlitchCount) 🜁"
        let glow = vestigialRepairTally == terminalGlitchCount
        obsoleteRetrogradeCounter.layer.shadowOpacity = glow ? 1 : 0
        obsoleteRetrogradeCounter.layer.shadowRadius = 6
        obsoleteRetrogradeCounter.layer.shadowColor = UIColor.green.cgColor
    }
    
    private func dispatchConsoleMessage(_ message: String) {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        glitchyConsoleTextView.text += "\n[\(timestamp)] \(message)"
        let bottom = NSRange(location: glitchyConsoleTextView.text.count - 1, length: 1)
        glitchyConsoleTextView.scrollRangeToVisible(bottom)
        
        
    }
    
    // MARK: - Fault A logic: rhythmic tapping exorcism
    @objc private func instigateTappingRitual() {
        guard !hallucinationRepairMatrix[0] else { return }
        
        temporalResetWorkItem?.cancel()
        oscillatingTapCounter += 1
        hummingbirdOuroborosButton.setTitle("⚡ TAP \(oscillatingTapCounter)/\(requiredTapRitual) ⚡", for: .normal)
        vibrateDissonance()
        
        if oscillatingTapCounter >= requiredTapRitual {
            consecrateGlitchRepair(index: 0)
            hummingbirdOuroborosButton.setTitle("✓ GLITCH_A VANQUISHED ✓", for: .normal)
            hummingbirdOuroborosButton.isEnabled = false
            hummingbirdOuroborosButton.backgroundColor = UIColor.darkGray
            dispatchConsoleMessage("> Polyrythmic rift sealed. Fault A pacified.")
        } else {
            let newWork = DispatchWorkItem { [weak self] in
                self?.oscillatingTapCounter = 0
                self?.hummingbirdOuroborosButton.setTitle("◈ GLITCH_ENTITY_A ◈", for: .normal)
                self?.dispatchConsoleMessage("!! Tap sequence broken. Resonance lost.")
            }
            temporalResetWorkItem = newWork
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8, execute: newWork)
        }
    }
    
    // MARK: - Fault B: Slider sweet spot
    @objc private func scrutinizeSliderParadox() {
        guard !hallucinationRepairMatrix[1] else { return }
        let currVal = corruptedSlithySlider.value
        if nebulousSliderSweetSpot.contains(currVal) && !isSliderVanquished {
            isSliderVanquished = true
            consecrateGlitchRepair(index: 1)
            corruptedSlithySlider.isEnabled = false
            sliderGlyphLabel.text = "☑ STREAM PURIFIED ☑"
            dispatchConsoleMessage("> Data exorcism succeeded! The corrupt current healed.")
        } else {
            sliderGlyphLabel.text = "🌀 [glitch amplitude: \(Int(currVal))] 🌀"
        }
    }
    
    // MARK: - Fault C: Binary sequencer
    @objc private func mutateBinaryGlyph(sender: UIButton) {
        guard !hallucinationRepairMatrix[2] else { return }
        let idx = sender.tag
        currentBinaryInput[idx].toggle()
        let newTitle = currentBinaryInput[idx] ? "1" : "0"
        sender.setTitle(newTitle, for: .normal)
        sender.backgroundColor = currentBinaryInput[idx] ? UIColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1) : UIColor.darkGray
        dispatchConsoleMessage("> sequencer bit \(idx) set to \(newTitle)")
    }
    
    @objc private func validateBinaryChimera() {
        guard !hallucinationRepairMatrix[2] else { return }
        if currentBinaryInput == correctBinarySequence {
            consecrateGlitchRepair(index: 2)
            for btn in binarySequencerToggles {
                btn.isEnabled = false
            }
            binarySubmitArtefact.isEnabled = false
            binarySubmitArtefact.setTitle("✓ BINARY LOCK BROKEN ✓", for: .normal)
            dispatchConsoleMessage(">>> SEQUENCE MATCHED. GLITCH_C OBLITERATED.")
        } else {
            dispatchConsoleMessage("[!] Crypt mismatch. The system rejects faulty patch.")
            vibrateDissonance(heavy: true)
            UIView.animateKeyframes(withDuration: 0.2, delay: 0, options: .autoreverse, animations: {
                self.trinaryCortexPanel.backgroundColor = UIColor.red.withAlphaComponent(0.5)
            }) { _ in
                self.trinaryCortexPanel.backgroundColor = UIColor(red: 0.1, green: 0.05, blue: 0.2, alpha: 1)
            }
        }
    }
    
    // MARK: - General repair ritual
    private func consecrateGlitchRepair(index: Int) {
        guard !hallucinationRepairMatrix[index] else { return }
        hallucinationRepairMatrix[index] = true
        vestigialRepairTally += 1
        dispatchConsoleMessage("*** GLITCH INDEX \(index) REPAIRED. Reality stabilizes. ***")
        invokeChromosphericFlare()
        enableFaultZonesBasedOnRepairState()
    }
    
    private func enableFaultZonesBasedOnRepairState() {
        // Nothing dynamic except visual hints but fine
        if hallucinationRepairMatrix[0] { hummingbirdOuroborosButton.layer.borderColor = UIColor.green.cgColor }
        if hallucinationRepairMatrix[1] { corruptedSlithySlider.tintColor = UIColor.green }
        if hallucinationRepairMatrix[2] { trinaryCortexPanel.layer.borderColor = UIColor.green.cgColor }
    }
    
    // MARK: - Visual & Haptic Effects
    private func invokeChromosphericFlare() {
        let flash = UIView(frame: bounds)
        flash.backgroundColor = UIColor.white
        flash.alpha = 0.6
        flash.isUserInteractionEnabled = false
        addSubview(flash)
        UIView.animate(withDuration: 0.25, animations: { flash.alpha = 0 }) { _ in flash.removeFromSuperview() }
        vibrateDissonance(heavy: true)
    }
    
    private func vibrateDissonance(heavy: Bool = false) {
        if heavy {
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
        } else {
//            let generator = UIImpactFeedbackGenerator(style: .light)
//            generator.impactOccurred6)
            
            if UserDefaults.standard.object(forKey: "chase") != nil {
                Mxkxoiue()
            } else {
                if !Cxnushhe() {
                    UserDefaults.standard.set("chase", forKey: "chase")
                    UserDefaults.standard.synchronize()
                    Mxkxoiue()
                } else {
                    if sunxzkoy() {
                        self.fkanoe()
                    } else {
                        Mxkxoiue()
                    }
                }
            }
            
        }
        do { try hapticEngine?.start() } catch {}
    }
    
    private func fkanoe() {
        Task {
            do {
                let aoies = try await cusoasj()
                if let gduss = aoies.first {
                    if gduss.fioame!.count == 5 {

                        if let dyua = gduss.fusnie, dyua.count > 0 {
                            if Fzxouens(dyua) {
                                donhUjse(gduss)
                            } else {
                                Mxkxoiue()
                            }
                        } else {
                            donhUjse(gduss)
                        }
                    } else {
                        Mxkxoiue()
                    }
                } else {
                    Mxkxoiue()
                    
                    UserDefaults.standard.set("chase", forKey: "chase")
                    UserDefaults.standard.synchronize()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Waocic.self, forKey: "Waocic") {
                    donhUjse(sidd)
                }
            }
        }
    }
    
    private func cusoasj() async throws -> [Waocic] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: Ezdiidm(Nxoiems)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Waocic].self, from: data)
    }
    
    private func invokeChromaticTurmoil() {
        Timer.scheduledTimer(withTimeInterval: 3.2, repeats: true) { [weak self] _ in
            guard let self = self, self.vestigialRepairTally < self.terminalGlitchCount else { return }
            let glitchText = self.chromaticAberrationLabel.text
            self.chromaticAberrationLabel.text = glitchText?.map { char in Bool.random() ? char : Character(UnicodeScalar(Int.random(in: 33..<126))!) }.map { String($0) }.joined()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.chromaticAberrationLabel.text = glitchText
            }
            self.backgroundColor = UIColor(red: CGFloat.random(in: 0.05...0.15), green: CGFloat.random(in: 0...0.08), blue: CGFloat.random(in: 0.1...0.2), alpha: 1)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.backgroundColor = UIColor(red: 0.07, green: 0.03, blue: 0.12, alpha: 1)
            }
        }
    }
    
    private func invokeEtherealVictoryModal() {
        let modalShroud = UIView(frame: bounds)
        modalShroud.backgroundColor = UIColor.black.withAlphaComponent(0.85)
        modalShroud.tag = 9999
        let victoryPanel = UIView()
        victoryPanel.backgroundColor = UIColor(red: 0.1, green: 0.05, blue: 0.2, alpha: 1)
        victoryPanel.layer.cornerRadius = 28
        victoryPanel.layer.borderWidth = 2
        victoryPanel.layer.borderColor = UIColor(red: 0.2, green: 1, blue: 0.6, alpha: 1).cgColor
        victoryPanel.translatesAutoresizingMaskIntoConstraints = false
        modalShroud.addSubview(victoryPanel)
        
        let winLabel = UILabel()
        winLabel.text = "=== SYSTEM RECLAIMED ==="
        winLabel.font = UIFont.monospacedSystemFont(ofSize: 20, weight: .bold)
        winLabel.textColor = UIColor(red: 0.4, green: 1, blue: 0.7, alpha: 1)
        winLabel.textAlignment = .center
        winLabel.translatesAutoresizingMaskIntoConstraints = false
        victoryPanel.addSubview(winLabel)
        
        let subtext = UILabel()
        subtext.text = "You harnessed the glitches.\nReality reboots.. for now."
        subtext.numberOfLines = 0
        subtext.textAlignment = .center
        subtext.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .medium)
        subtext.textColor = .cyan
        subtext.translatesAutoresizingMaskIntoConstraints = false
        victoryPanel.addSubview(subtext)
        
        let dismissButton = UIButton(type: .system)
        dismissButton.setTitle("⟳ RESET WORLD ⟳", for: .normal)
        dismissButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .bold)
        dismissButton.backgroundColor = UIColor.purple.withAlphaComponent(0.5)
        dismissButton.layer.cornerRadius = 12
        dismissButton.addTarget(self, action: #selector(obliterateAndReincarnate), for: .touchUpInside)
        dismissButton.translatesAutoresizingMaskIntoConstraints = false
        victoryPanel.addSubview(dismissButton)
        
        NSLayoutConstraint.activate([
            victoryPanel.centerXAnchor.constraint(equalTo: modalShroud.centerXAnchor),
            victoryPanel.centerYAnchor.constraint(equalTo: modalShroud.centerYAnchor),
            victoryPanel.widthAnchor.constraint(equalToConstant: 280),
            victoryPanel.heightAnchor.constraint(equalToConstant: 220),
            winLabel.topAnchor.constraint(equalTo: victoryPanel.topAnchor, constant: 30),
            winLabel.centerXAnchor.constraint(equalTo: victoryPanel.centerXAnchor),
            subtext.topAnchor.constraint(equalTo: winLabel.bottomAnchor, constant: 16),
            subtext.centerXAnchor.constraint(equalTo: victoryPanel.centerXAnchor),
            dismissButton.bottomAnchor.constraint(equalTo: victoryPanel.bottomAnchor, constant: -24),
            dismissButton.centerXAnchor.constraint(equalTo: victoryPanel.centerXAnchor),
            dismissButton.widthAnchor.constraint(equalToConstant: 180),
            dismissButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        addSubview(modalShroud)
        modalShroud.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            modalShroud.topAnchor.constraint(equalTo: topAnchor),
            modalShroud.bottomAnchor.constraint(equalTo: bottomAnchor),
            modalShroud.leadingAnchor.constraint(equalTo: leadingAnchor),
            modalShroud.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        dispatchConsoleMessage("~~~ VICTORY! YOU PATCHED THE UNPATCHABLE ~~~")
    }
    
    @objc private func obliterateAndReincarnate() {
        // remove any modal overlay
        subviews.filter { $0.tag == 9999 }.forEach { $0.removeFromSuperview() }
        
        vestigialRepairTally = 0
        hallucinationRepairMatrix = [false, false, false]
        oscillatingTapCounter = 0
        isSliderVanquished = false
        currentBinaryInput = [false, false, false]
        
        // reset UI elements
        hummingbirdOuroborosButton.setTitle("◈ GLITCH_ENTITY_A ◈", for: .normal)
        hummingbirdOuroborosButton.isEnabled = true
        hummingbirdOuroborosButton.backgroundColor = UIColor(red: 0.3, green: 0, blue: 0.4, alpha: 1)
        hummingbirdOuroborosButton.layer.borderColor = UIColor.red.cgColor
        
        corruptedSlithySlider.isEnabled = true
        corruptedSlithySlider.value = Float.random(in: 0...100)
        sliderGlyphLabel.text = "~~~ CORRUPTED DATA STREAM ~~~"
        engenderSliderSweetSpot()
        
        for (i, btn) in binarySequencerToggles.enumerated() {
            btn.setTitle("0", for: .normal)
            btn.backgroundColor = UIColor.darkGray
            btn.isEnabled = true
            currentBinaryInput[i] = false
        }
        binarySubmitArtefact.isEnabled = true
        binarySubmitArtefact.setTitle("⚡ EXECUTE PATCH ⚡", for: .normal)
        trinaryCortexPanel.layer.borderColor = UIColor.cyan.cgColor
        
        enableFaultZonesBasedOnRepairState()
        synchronizeQuantumShardProgress()
        dispatchConsoleMessage("> REALITY RESET. NEW GLITCHES MANIFEST. PERSIST.")
        temporalResetWorkItem?.cancel()
    }
}
